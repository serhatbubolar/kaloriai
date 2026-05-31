const functions = require('firebase-functions');
const admin = require('firebase-admin');

// Firebase Admin SDK'yı başlat
admin.initializeApp();
const db = admin.firestore();

// Toplu mesaj gönderme - Basit ve direkt çalışan versiyon
exports.sendBulkMessage = functions.firestore
  .document('admin_messages/{messageId}')
  .onCreate(async (snap, context) => {
    try {
      const message = snap.data();
      
      // Eğer zaten gönderildiyse veya type bulk değilse atla
      if (message.sent === true || message.type !== 'bulk') {
        return null;
      }

      console.log('Toplu mesaj işleniyor:', message.title);

      const messageData = {
        title: message.title || 'Bildirim',
        body: message.body || '',
        type: 'bulk',
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        read: false,
      };

      // Tüm kullanıcıları getir
      const usersSnapshot = await db.collection('users').get();
      
      if (usersSnapshot.empty) {
        console.log('Kullanıcı bulunamadı');
        await snap.ref.update({ sent: true, totalSent: 0 });
        return null;
      }

      console.log(`${usersSnapshot.size} kullanıcıya mesaj gönderiliyor`);

      // Her kullanıcıya mesaj ekle
      const batches = [];
      let currentBatch = db.batch();
      let count = 0;
      let totalSent = 0;

      for (const userDoc of usersSnapshot.docs) {
        const messageRef = db
          .collection('users')
          .doc(userDoc.id)
          .collection('messages')
          .doc();
        
        currentBatch.set(messageRef, messageData);
        count++;
        totalSent++;

        if (count === 500) {
          batches.push(currentBatch);
          currentBatch = db.batch();
          count = 0;
        }
      }

      if (count > 0) {
        batches.push(currentBatch);
      }

      // Tüm batch'leri commit et
      for (const batch of batches) {
        await batch.commit();
      }

      // Admin mesajını güncelle
      await snap.ref.update({
        sent: true,
        totalSent: totalSent,
      });

      console.log(`✅ ${totalSent} kullanıcıya mesaj gönderildi`);
      return null;
    } catch (error) {
      console.error('Hata:', error);
      await snap.ref.update({
        sent: false,
        error: error.message,
      });
      return null;
    }
  });

// Zamanlanmış mesaj kontrolü
exports.checkScheduledMessages = functions.pubsub
  .schedule('every 1 minutes')
  .onRun(async (context) => {
    try {
      console.log('⏰ Zamanlanmış mesaj kontrolü başlatıldı');
      const now = admin.firestore.Timestamp.now();
      const nowDate = now.toDate();
      console.log('Şu anki zaman (UTC):', nowDate.toISOString());
      
      // Önce sadece status ile filtrele, sonra scheduledTime kontrolü yap
      // Bu şekilde composite index gereksinimi azalır
      const pendingMessages = await db
        .collection('scheduled_messages')
        .where('status', '==', 'pending')
        .get();
      
      console.log(`Bekleyen mesaj sayısı (pending): ${pendingMessages.size}`);
      
      // Tüm scheduled_messages'ı da kontrol et (debug için)
      const allMessages = await db.collection('scheduled_messages').get();
      console.log(`Toplam zamanlanmış mesaj sayısı: ${allMessages.size}`);
      
      if (allMessages.size > 0) {
        allMessages.docs.forEach(doc => {
          const data = doc.data();
          const scheduledTime = data.scheduledTime;
          const scheduledDate = scheduledTime ? scheduledTime.toDate() : null;
          const timeDiff = scheduledDate ? Math.round((scheduledDate - nowDate) / 1000 / 60) : null;
          console.log(`📋 Mesaj ID: ${doc.id}`);
          console.log(`   Başlık: ${data.title}`);
          console.log(`   Status: ${data.status}`);
          console.log(`   Zamanlanmış (UTC): ${scheduledDate ? scheduledDate.toISOString() : 'YOK'}`);
          console.log(`   Kalan süre: ${timeDiff !== null ? (timeDiff > 0 ? `${timeDiff} dakika` : `${Math.abs(timeDiff)} dakika geçmiş`) : 'Bilinmiyor'}`);
        });
      }
      
      // Zamanı gelmiş mesajları filtrele (UTC üzerinden karşılaştır)
      // scheduledTime zaten UTC olarak kaydedilmiş (admin_service.dart'da 3 saat çıkarılmış)
      // Bu yüzden direkt UTC zamanlarını karşılaştırmalıyız
      // Dakika bazında kontrol yaparak, saniye farklarından kaynaklanan erken gönderimleri önle
      // Sadece 'pending' durumundaki mesajları işle (sending veya sent olanları atla)
      const scheduledMessages = pendingMessages.docs.filter(doc => {
        const data = doc.data();
        const scheduledTime = data.scheduledTime;
        if (!scheduledTime) {
          console.log(`⚠️ Mesaj ${doc.id} için scheduledTime yok`);
          return false;
        }
        // scheduledTime UTC olarak kaydedilmiş, direkt UTC ile karşılaştır
        const scheduledDate = scheduledTime.toDate();
        
        // Dakika bazında kontrol yap (saniye ve milisaniye farklarını göz ardı et)
        // Her iki zamanı da dakika cinsine çevir (epoch time'dan dakika cinsine)
        const scheduledMinutes = Math.floor(scheduledDate.getTime() / (1000 * 60));
        const nowMinutes = Math.floor(nowDate.getTime() / (1000 * 60));
        
        // Zamanı gelmiş mi kontrol et (dakika bazında)
        const isReady = scheduledMinutes <= nowMinutes;
        
        if (isReady) {
          const diffMinutes = nowMinutes - scheduledMinutes;
          console.log(`✅ Mesaj ${doc.id} zamanı geldi: ${scheduledDate.toISOString()} (UTC) - ${diffMinutes} dakika geçti`);
        } else {
          const diffMinutes = scheduledMinutes - nowMinutes;
          console.log(`⏳ Mesaj ${doc.id} henüz zamanı gelmedi: ${diffMinutes} dakika kaldı`);
        }
        return isReady;
      });

      console.log(`Zamanı gelmiş mesaj sayısı: ${scheduledMessages.length}`);

      if (scheduledMessages.length === 0) {
        console.log('Gönderilecek zamanlanmış mesaj yok');
        return null;
      }

      for (const doc of scheduledMessages) {
        const message = doc.data();
        console.log(`Zamanlanmış mesaj işleniyor: ${message.title}`);
        console.log(`Zamanlanmış zaman: ${message.scheduledTime.toDate().toISOString()}`);
        
        try {
          // Atomik işlem: Status'ü 'sending' olarak güncelle
          // Bu sayede aynı mesaj 2 kez işlenemez
          const updateResult = await doc.ref.update({
            status: 'sending',
            processingStartedAt: admin.firestore.FieldValue.serverTimestamp(),
          }).catch(() => null);
          
          // Eğer güncelleme başarısız olduysa (mesaj zaten işleniyor), atla
          if (updateResult === null) {
            console.log(`⚠️ Mesaj ${doc.id} zaten işleniyor, atlanıyor`);
            continue;
          }
          
          // Mesajın hala 'pending' olduğunu kontrol et (race condition önleme)
          const currentDoc = await doc.ref.get();
          const currentData = currentDoc.data();
          if (currentData && currentData.status !== 'sending') {
            console.log(`⚠️ Mesaj ${doc.id} durumu değişti, atlanıyor`);
            continue;
          }

          const messageData = {
            title: message.title || 'Bildirim',
            body: message.body || '',
            type: 'scheduled',
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
            read: false,
          };

          // Zamanlanmış mesajlar her zaman tüm kullanıcılara gönderilir
          const usersSnapshot = await db.collection('users').get();
          
          console.log(`Kullanıcı sayısı: ${usersSnapshot.size}`);
          
          if (usersSnapshot.empty) {
            console.log('Kullanıcı bulunamadı, mesaj atlanıyor');
            await doc.ref.update({
              status: 'error',
              error: 'Kullanıcı bulunamadı',
            });
            continue;
          }

          const batches = [];
          let currentBatch = db.batch();
          let count = 0;
          let totalSent = 0;

          for (const userDoc of usersSnapshot.docs) {
            const messageRef = db
              .collection('users')
              .doc(userDoc.id)
              .collection('messages')
              .doc();
            
            currentBatch.set(messageRef, messageData);
            count++;
            totalSent++;

            if (count === 500) {
              batches.push(currentBatch);
              currentBatch = db.batch();
              count = 0;
            }
          }

          if (count > 0) {
            batches.push(currentBatch);
          }

          console.log(`${batches.length} batch commit ediliyor...`);
          for (const batch of batches) {
            await batch.commit();
          }

          console.log(`✅ ${totalSent} kullanıcıya zamanlanmış mesaj gönderildi`);

          // Zamanlanmış mesajı 'sent' olarak güncelle
          await doc.ref.update({
            status: 'sent',
            sentAt: admin.firestore.FieldValue.serverTimestamp(),
          });

          console.log(`✅ Zamanlanmış mesaj başarıyla gönderildi: ${message.title}`);
        } catch (error) {
          console.error(`❌ Zamanlanmış mesaj gönderme hatası (${doc.id}):`, error);
          await doc.ref.update({
            status: 'error',
            error: error.message,
          });
        }
      }

      return null;
    } catch (error) {
      console.error('❌ Zamanlanmış mesaj kontrolü hatası:', error);
      return null;
    }
  });
