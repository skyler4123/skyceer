export default {
  key: "reception",
  icon: "badge",
  title: {
    en: "Reception",
    es: "Recepción",
    fr: "Réception",
    id: "Penerimaan",
    vi: "Lễ tân"
  },
  questions: [
    {
      slug: "what-reception-tracks",
      question: {
        en: "What does Reception track?",
        es: "¿Qué rastrea la recepción?",
        fr: "Qu'est-ce que la piste de réception?",
        id: "Apa itu Reseption track?",
        vi: "Lễ tân theo dõi những gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Reception answers one question at a glance: who is inside, who is waiting, and who is still expected. It tracks guest visits, held parcels, room readiness, today's non-visit appointments, and the receptionist's scheduled shift. It refreshes every 20 seconds without losing your form or filter, and every count comes from a real record rather than a decorative label.",
            es: "La recepción responde de un vistazo a una pregunta: quién está dentro, quién espera y a quién se espera todavía. Realiza un seguimiento de las visitas de los huéspedes, los paquetes retenidos, la disponibilidad de las habitaciones, las citas sin visitas de hoy y el turno programado de la recepcionista. Se actualiza cada 20 segundos sin perder la forma ni el filtro, y cada recuento proviene de un registro real en lugar de una etiqueta decorativa.",
            fr: "La réception répond à une question en un coup d'œil : qui est à l'intérieur, qui attend et qui est encore attendu. Il suit les visites des invités, a tenu des colis, l'état de préparation de la salle, les rendez-vous de non-visites d'aujourd'hui, et le quart de travail prévu de la réceptionniste. Il se rafraîchit toutes les 20 secondes sans perdre votre forme ou filtre, et chaque nombre provient d'un véritable disque plutôt qu'une étiquette décorative.",
            id: "Penerimaan menjawab satu pertanyaan sekilas: yang ada di dalam, yang menunggu, dan yang masih diharapkan. Ini melacak kunjungan tamu, paket diadakan, kesiapan kamar, hari ini non-kunjungan janji, dan jadwal pergeseran resepsionis. Ini menyegarkan setiap 20 detik tanpa kehilangan bentuk atau filter, dan setiap jumlah berasal dari catatan nyata bukan label dekoratif.",
            vi: "Lễ tân trả lời một câu hỏi trong nháy mắt: ai đang ở trong, ai đang chờ và ai còn dự kiến đến. Màn hình theo dõi lượt khách, bưu phẩm đang giữ, tình trạng phòng, các cuộc hẹn không phải khách trong ngày và ca làm đã lên lịch của lễ tân. Trang tự làm mới mỗi 20 giây mà không mất biểu mẫu hay bộ lọc, và mọi con số đến từ bản ghi thật chứ không phải nhãn trang trí."
          }
        }
      ]
    },
    {
      slug: "what-counts-as-visitor",
      question: {
        en: "What counts as a visitor, and why don’t all bookings appear?",
        es: "¿Qué se considera visitante y por qué no aparecen todas las reservas?",
        fr: "Ce qui compte en tant que visiteur, et pourquoi toutes les réservations n'apparaissent-elles pas?",
        id: "Apa yang dianggap sebagai pengunjung, dan mengapa tidak semua booking muncul?",
        vi: "Ai được tính là khách đến và vì sao không phải mọi lượt đặt chỗ đều hiện?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A visitor is an Event marked as a reception visit and linked to a Customer. A facility booking without a guest is not a visitor, even if it occupies a room, because there is nobody at the front desk to check in. Those bookings appear in the Appointments panel instead of the visitor queue, so the lobby count stays honest. If a guest is missing, attach a customer to the visit rather than changing the booking type.",
            es: "Un visitante es un Evento marcado como visita de recepción y vinculado a un Cliente. Una reserva de instalación sin un huésped no es un visitante, incluso si ocupa una habitación, porque no hay nadie en la recepción para registrarse. Esas reservas aparecen en el panel de Citas en lugar de en la cola de visitantes, por lo que el recuento del lobby se mantiene honesto. Si falta un huésped, adjunte un cliente a la visita en lugar de cambiar el tipo de reserva.",
            fr: "Un visiteur est un événement marqué comme une visite de réception et lié à un client. Une réservation d'installation sans invité n'est pas un visiteur, même si elle occupe une chambre, parce qu'il n'y a personne à la réception à enregistrer. Ces réservations apparaissent dans le panneau Rendez-vous au lieu de la file d'attente des visiteurs, de sorte que le compte de lobby reste honnête. Si un client manque, rattacher un client à la visite plutôt que de changer le type de réservation.",
            id: "Pengunjung adalah acara yang ditandai sebagai kunjungan resepsi dan terkait dengan Pelanggan. Sebuah fasilitas pemesanan tanpa tamu bukan pengunjung, bahkan jika menempati kamar, karena tidak ada seorang pun di meja depan untuk check in Mereka booking muncul di menu panel bukannya antrian pengunjung, sehingga jumlah lobi tetap jujur. Jika seorang tamu hilang, melampirkan pelanggan ke kunjungan daripada mengubah tipe pemesanan.",
            vi: "Khách đến là một Sự kiện được đánh dấu là lượt lễ tân và có liên kết Khách hàng. Một lượt đặt phòng không có khách không phải khách đến, kể cả khi chiếm phòng, vì không có ai ở quầy để check-in. Những lượt đó hiện trong bảng Cuộc hẹn thay vì hàng đợi khách, nên số người ở sảnh vẫn đúng. Nếu thiếu khách, hãy gắn khách hàng vào lượt thay vì đổi loại đặt chỗ."
          }
        }
      ]
    },
    {
      slug: "walk-in-versus-pre-register",
      question: {
        en: "How do walk-in check-in and pre-registration differ?",
        es: "¿En qué se diferencian el check-in sin cita previa y el registro previo?",
        fr: "En quoi l'enregistrement et le préenregistrement sont-ils différents?",
        id: "Bagaimana cara berjalan-di check-in dan sebelum pendaftaran berbeda?",
        vi: "Check-in khách tại quầy và đăng ký trước khác nhau thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Walk-in check-in is for someone standing at the desk now: name and visitor company are required, while host, room, and VIP are optional, and the visit starts in the lobby. Pre-registration is for a future guest: you choose a branch-local date, start time, and optional end time, and the visit starts as Expected. Pre-registration allows a room overlap because it is a plan, not a locked reservation; use Booking when the room must be conflict-checked.",
            es: "El check-in sin cita previa es para alguien que está parado en el escritorio ahora: el nombre y la compañía del visitante son obligatorios, mientras que el anfitrión, la habitación y el VIP son opcionales, y la visita comienza en el lobby. La preinscripción es para un futuro huésped: usted elige una fecha local en la sucursal, una hora de inicio y una hora de finalización opcional, y la visita comienza como se esperaba. La preinscripción permite la superposición de una habitación porque es un plan, no una reserva bloqueada; Utilice Reservas cuando la habitación deba comprobarse en caso de conflicto.",
            fr: "L'enregistrement est pour quelqu'un qui se tient au bureau maintenant : nom et compagnie de visiteurs sont nécessaires, tandis que l'hôte, la chambre et VIP sont optionnels, et la visite commence dans le hall. Pré-inscription est pour un futur invité: vous choisissez une date de branche-local, l'heure de début, et l'heure de fin optionnelle, et la visite commence comme prévu. Pré-inscription permet un chevauchement de la salle parce que c'est un plan, pas une réservation verrouillée; utiliser Réservation quand la salle doit être contrôlée par conflit.",
            id: "Walk-in check-in adalah untuk seseorang berdiri di meja sekarang: nama dan perusahaan pengunjung diperlukan, sementara host, kamar, dan VIP adalah opsional, dan kunjungan dimulai di lobi. Pendaftaran untuk tamu masa depan: Anda memilih tanggal lokal, mulai waktu, dan waktu akhir opsional, dan kunjungan dimulai seperti yang diharapkan. Pendaftaran sebelum memungkinkan sebuah ruangan tumpang tindih karena ini adalah rencana, bukan reservasi terkunci; gunakan booking ketika ruangan harus bertentangan-diperiksa.",
            vi: "Check-in tại quầy dành cho người đang đứng ở quầy: bắt buộc có tên và công ty của khách, còn người chủ trì, phòng và VIP là tùy chọn; lượt bắt đầu ở trạng thái ở sảnh. Đăng ký trước dành cho khách tương lai: chọn ngày, giờ bắt đầu và giờ kết thúc tùy chọn theo chi nhánh; lượt bắt đầu ở trạng thái Dự kiến. Đăng ký trước cho phép trùng phòng vì đây là kế hoạch, không phải đặt chỗ đã khóa; dùng Booking khi cần kiểm tra xung đột phòng."
          }
        }
      ]
    },
    {
      slug: "reception-statuses",
      question: {
        en: "What do Expected, Lobby, Inside, and Departed mean?",
        es: "¿Qué significan Esperado, Lobby, Dentro y Partidos?",
        fr: "Qu'est-ce que signifie l'attente, le lobby, l'intérieur et le départ?",
        id: "Apa yang diharapkan, Lobby, Di dalam, dan Arti almarhum?",
        vi: "Dự kiến, Ở sảnh, Bên trong và Đã rời có ý nghĩa gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Expected means the visit is pending or draft and should start today. Lobby means the guest has arrived and is confirmed but has not gone inside. Inside means the visit is in progress; Departed means it is completed. The actions follow the same order: They've arrived moves Expected to Lobby, Mark inside moves Lobby to Inside, Check out moves Inside to Departed, and Reopen brings a departed visit back inside when it was closed too early.",
            es: "Esperado significa que la visita está pendiente o en borrador y debería comenzar hoy. Lobby significa que el huésped ha llegado y está confirmado, pero no ha entrado. Interior significa que la visita está en curso; Partió significa que está completo. Las acciones siguen el mismo orden: Han llegado mueve Esperado a Lobby, Marcar adentro mueve Lobby a Adentro, Verificar mueve Adentro a Departed y Reabrir trae una visita que salió de regreso al interior cuando se cerró demasiado temprano.",
            fr: "La visite est en cours ou devrait commencer aujourd'hui. Lobby signifie que l'invité est arrivé et est confirmé mais n'est pas entré. À l'intérieur, la visite est en cours; Départ signifie qu'il est terminé. Les actions suivent le même ordre : Ils sont arrivés Mouvements attendus pour le lobby, marquez les mouvements à l'intérieur Lobby à l'intérieur, vérifiez les mouvements à l'intérieur pour quitter, et Réouvrir apporte une visite de retour à l'intérieur quand il a été fermé trop tôt.",
            id: "Diduga berarti kunjungan tertunda atau draft dan harus mulai hari ini. Lobby berarti tamu telah tiba dan dikonfirmasi tapi belum masuk ke dalam. Di dalam berarti kunjungan sedang berlangsung; Meninggal berarti selesai. Tindakan mengikuti perintah yang sama: Mereka telah tiba bergerak Diharapkan untuk Lobby, Mark di dalam bergerak Lobby ke Dalam, Periksa bergerak Dalam ke Disparted, dan Reopen membawa berangkat kunjungan kembali ke dalam ketika ditutup terlalu dini.",
            vi: "Dự kiến nghĩa là lượt đang chờ hoặc nháp và dự kiến bắt đầu hôm nay. Ở sảnh nghĩa là khách đã đến và được xác nhận nhưng chưa vào trong. Bên trong nghĩa là lượt đang diễn ra; Đã rời nghĩa là đã hoàn tất. Các thao tác theo cùng thứ tự: Khách đã đến chuyển Dự kiến sang Ở sảnh, Đánh dấu đã vào chuyển Ở sảnh sang Bên trong, Check out chuyển Bên trong sang Đã rời, và Mở lại đưa lượt đã rời trở lại bên trong khi bị đóng quá sớm."
          }
        }
      ]
    },
    {
      slug: "notify-host-and-badge",
      question: {
        en: "How do I notify a host and print a visitor badge?",
        es: "¿Cómo notifico a un anfitrión e imprimo una credencial de visitante?",
        fr: "Comment aviser un hôte et imprimer un badge de visiteur?",
        id: "Bagaimana cara memberitahu tuan rumah dan mencetak lencana pengunjung?",
        vi: "Làm sao báo người chủ trì và in thẻ khách?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "On a lobby or inside visitor card, choose Notify host. The app creates one direct in-app notification for that host and records the time; choosing Notify again creates another notification. If the visit has no host, the action is inert and says there is nobody to notify. Print visitor badge opens the browser print dialog with only that visit's badge, containing company, visitor name and company, host, room, branch, time, and reference. There is no label-printer integration.",
            es: "En una tarjeta de vestíbulo o de visitante interior, elija Notificar al anfitrión. La aplicación crea una notificación directa dentro de la aplicación para ese host y registra la hora; Al elegir Notificar nuevamente se crea otra notificación. Si la visita no tiene anfitrión, la acción es inerte y dice que no hay nadie a quien avisar. Imprimir credencial de visitante abre el cuadro de diálogo de impresión del navegador solo con el credencial de esa visita, que contiene la empresa, el nombre del visitante y la empresa, el anfitrión, la sala, la sucursal, la hora y la referencia. No hay integración de impresora de etiquetas.",
            fr: "Sur un lobby ou à l'intérieur de la carte de visiteur, choisissez Avertissez l'hôte. L'application crée une notification directe dans l'application pour cet hôte et enregistre l'heure; le choix d'Avertir à nouveau crée une autre notification. Si la visite n'a pas d'hôte, l'action est inerte et dit qu'il n'y a personne à prévenir. Imprimer le badge du visiteur ouvre la boîte de dialogue d'impression du navigateur avec seulement le badge de la visite, contenant l'entreprise, le nom du visiteur et l'entreprise, l'hôte, la salle, la branche, l'heure et la référence. Il n'y a pas d'intégration label-printer.",
            id: "Di lobi atau di dalam kartu pengunjung, pilih pembawa berita. Aplikasi ini membuat satu pemberitahuan in-app langsung untuk host itu dan merekam waktu; memilih Pemberitahuan lagi menciptakan pemberitahuan lain. Jika kunjungan tidak memiliki tuan rumah, tindakan inert dan mengatakan tidak ada orang untuk memberitahu. Lencana pengunjung cetak membuka dialog peramban dengan hanya lencana kunjungan itu, berisi perusahaan, nama pengunjung dan perusahaan, host, kamar, cabang, waktu, dan referensi. Tidak ada integrasi label- pencetak.",
            vi: "Trên thẻ khách đang ở sảnh hoặc bên trong, chọn Báo người chủ trì. Ứng dụng tạo một thông báo trực tiếp trong ứng dụng cho người đó và ghi lại thời gian; chọn Báo lại sẽ tạo thêm một thông báo. Nếu lượt không có người chủ trì, thao tác không hoạt động và báo không có ai để báo. In thẻ khách mở hộp thoại in của trình duyệt chỉ với thẻ của lượt đó, gồm công ty, tên và công ty của khách, người chủ trì, phòng, chi nhánh, thời gian và mã tham chiếu. Không có tích hợp máy in nhãn."
          }
        }
      ]
    },
    {
      slug: "reception-parcels",
      question: {
        en: "How do I log, notify, and hand over a parcel?",
        es: "¿Cómo registro, notifico y entrego un paquete?",
        fr: "Comment enregistrer, prévenir et remettre un colis ?",
        id: "Bagaimana cara log, memberitahu, dan menyerahkan paket?",
        vi: "Làm sao ghi nhận, báo và trao bưu phẩm?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Choose Log delivery, enter the carrier, the recipient employee, and a short item summary, then save; the parcel appears under Parcels held. Notify sends one direct in-app notification to the recipient and records the time; Mark picked up completes the parcel and removes it from the held count. Parcels are Events with a parcel marker, so they have a real record and an audit trail. There is no locker assignment or waybill scan in this version.",
            es: "Elija Registrar entrega, ingrese el transportista, el empleado del destinatario y un breve resumen del artículo, luego guarde; el paquete aparece en Paquetes retenidos. Notify envía una notificación directa dentro de la aplicación al destinatario y registra la hora; Mark recogido completa el paquete y lo elimina del recuento retenido. Las parcelas son Eventos con un marcador de parcela, por lo que tienen un registro real y un seguimiento de auditoría. En esta versión no hay asignación de casilleros ni escaneo de cartas de porte.",
            fr: "Choisissez la livraison du journal, entrez le transporteur, l'employé destinataire et un bref résumé de l'article, puis enregistrez; le colis apparaît sous les colis détenus. Avis envoie un avis direct dans l'application au destinataire et enregistre l'heure; Mark ramassé complète le colis et le retire du compte retenu. Les colis sont des événements avec un marqueur de colis, donc ils ont un vrai dossier et une piste de vérification. Il n'y a pas d'attribution de casiers ni de scan dans cette version.",
            id: "Pilih pengiriman Log, masukkan pembawa, karyawan penerima, dan ringkasan item pendek, kemudian simpan; paket muncul di bawah Parcel diadakan. Beritahu mengirim satu pemberitahuan in-app langsung ke penerima dan rekaman waktu; Mark mengambil paket dan menghapusnya dari hitungan penahanan. Parcel adalah Events dengan penanda paket, sehingga mereka memiliki catatan nyata dan jejak audit. Tidak ada penempatan loker atau waybill scan dalam versi ini.",
            vi: "Chọn Ghi nhận giao hàng, nhập đơn vị vận chuyển, nhân viên nhận và mô tả ngắn món hàng, rồi lưu; bưu phẩm xuất hiện trong mục Bưu phẩm đang giữ. Báo sẽ gửi một thông báo trực tiếp trong ứng dụng cho người nhận và ghi thời gian; Đánh dấu đã nhận hoàn tất bưu phẩm và bỏ khỏi số đang giữ. Bưu phẩm là Sự kiện có dấu bưu phẩm, nên có bản ghi và nhật ký thật. Phiên bản này chưa có gán tủ hay quét vận đơn."
          }
        }
      ]
    },
    {
      slug: "reception-room-readiness",
      question: {
        en: "How is room readiness calculated?",
        es: "¿Cómo se calcula la disponibilidad de la habitación?",
        fr: "Comment calcule-t-on la disponibilité des locaux?",
        id: "Bagaimana ruang kesiapan dihitung?",
        vi: "Tình trạng phòng sẵn sàng được tính thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Reception counts room-like facilities and checks their current and next events. A room is ready when it has no visit or facility event occupying it now; the Rooms card shows ready over all room-like facilities for the branch. The Appointments panel lists today's non-visit facility events separately, so a booked room can be busy without appearing as a visitor. Facilities without a room-like category are not counted in the readiness card.",
            es: "La recepción cuenta las instalaciones similares a las habitaciones y comprueba sus eventos actuales y próximos. Una sala está lista cuando no hay ninguna visita o evento que la ocupe en ese momento; La tarjeta Habitaciones muestra listas todas las instalaciones similares a habitaciones de la sucursal. El panel de Citas enumera los eventos de las instalaciones que no son visitas de hoy por separado, por lo que una sala reservada puede estar ocupada sin aparecer como visitante. Las instalaciones sin una categoría similar a la de una habitación no se cuentan en la tarjeta de disponibilidad.",
            fr: "La réception compte les installations de type chambre et vérifie leurs événements actuels et prochains. Une chambre est prête lorsqu'elle n'a pas de visite ou d'événement d'installation l'occupant maintenant; la carte Rooms montre prêt sur toutes les installations de type chambre pour la succursale. Le panel des Rendez-vous liste les événements d'aujourd'hui non-visite les installations séparément, de sorte qu'une salle réservée peut être occupée sans apparaître comme un visiteur. Les installations sans catégorie de chambre ne sont pas comptées dans la carte de préparation.",
            id: "Penerimaan menghitung kamar - seperti fasilitas dan memeriksa mereka saat ini dan acara berikutnya. Sebuah ruangan siap ketika tidak memiliki kunjungan atau fasilitas acara menempati sekarang; kartu Rooms menunjukkan siap atas semua kamar-seperti fasilitas untuk cabang. Daftar panel Pengangkatan hari ini non-kunjungan peristiwa fasilitas secara terpisah, sehingga ruang dipesan dapat sibuk tanpa muncul sebagai pengunjung. Fasilitas tanpa ruang - seperti kategori tidak dihitung dalam kartu kesiapan.",
            vi: "Lễ tân đếm các cơ sở vật chất giống phòng và kiểm tra sự kiện hiện tại và kế tiếp của chúng. Phòng sẵn sàng khi không có lượt khách hoặc sự kiện cơ sở vật chất nào chiếm phòng lúc này; thẻ Phòng hiển thị số sẵn sàng trên tổng số phòng của chi nhánh. Bảng Cuộc hẹn liệt kê riêng các sự kiện cơ sở vật chất không phải khách trong ngày, nên phòng đã đặt có thể đang bận mà không hiện như khách. Cơ sở vật chất không thuộc danh mục giống phòng không được tính trong thẻ sẵn sàng."
          }
        }
      ]
    },
    {
      slug: "reception-notifications",
      status: "planned",
      question: {
        en: "Why doesn’t Reception send SMS, email, or push?",
        es: "¿Por qué Recepción no envía SMS, email o push?",
        fr: "Pourquoi la réception n'envoie-t-elle pas des SMS, des courriels ou des push ?",
        id: "Mengapa tidak Reseption mengirim SMS, email, atau push?",
        vi: "Vì sao Lễ tân không gửi SMS, email hay push?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Reception notifications are in-app only: one direct notification to the host or parcel recipient, visible in their in-app inbox. The app does not send SMS, email, or mobile push, and it does not call or broadcast to a PA system. This keeps the feature honest: the bell and the inbox are the delivery channel, and the card records when the notification was sent. External delivery channels are tracked in the backlog.",
            es: "Las notificaciones de recepción son solo en la aplicación: una notificación directa al anfitrión o al destinatario del paquete, visible en su bandeja de entrada en la aplicación. La aplicación no envía SMS, correo electrónico ni push móvil, y no llama ni transmite a un sistema de megafonía. Esto mantiene la funcionalidad honesta: la campana y la bandeja de entrada son el canal de entrega, y la tarjeta registra cuándo se envió la notificación. Los canales de entrega externos se rastrean en el trabajo pendiente.",
            fr: "Les notifications de réception sont in-app seulement : une notification directe au destinataire de l'hôte ou du colis, visible dans leur boîte de réception de l'application. L'application n'envoie pas de SMS, d'email ou de push mobile, et elle n'appelle pas ou ne diffuse pas un système PA. Cela maintient la fonctionnalité honnête: la cloche et la boîte de réception sont le canal de livraison, et la carte enregistre quand la notification a été envoyée. Les modes de prestation externes sont suivis dans l'arriéré.",
            id: "Pemberitahuan penerimaan hanya in- app: satu pemberitahuan langsung ke host atau penerima paket, terlihat dalam in- app mereka. Aplikasi ini tidak mengirim SMS, email, atau dorongan seluler, dan aplikasi ini tidak mengirim atau menyiarkan ke sistem PA. Hal ini membuat fitur jujur: bel dan inbox adalah saluran pengiriman, dan catatan kartu ketika pemberitahuan dikirim. Saluran pengiriman eksternal dilacak di backlog.",
            vi: "Thông báo Lễ tân chỉ ở trong ứng dụng: một thông báo trực tiếp cho người chủ trì hoặc người nhận bưu phẩm, hiển thị trong hộp thư ứng dụng của họ. Ứng dụng không gửi SMS, email hay push di động, và không gọi điện hay phát loa. Điều này giữ tính trung thực: chuông và hộp thư là kênh gửi, còn thẻ ghi lại thời điểm gửi. Các kênh gửi bên ngoài đang được ghi trong backlog."
          }
        }
      ]
    }
  ]
}
