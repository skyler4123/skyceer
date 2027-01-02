export default {
  key: "booking_facilities",
  icon: "meeting_room",
  title: {
    en: "Booking & facilities",
    es: "Reservas e instalaciones",
    fr: "Réservations et facilités",
    id: "Memboking & fasilitas",
    vi: "Đặt chỗ & cơ sở vật chất"
  },
  questions: [
    {
      slug: "what-is-a-booking",
      question: {
        en: "What is a booking in the app?",
        es: "¿Qué es una reserva en la aplicación?",
        fr: "Qu'est-ce qu'une réservation dans l'application?",
        id: "Apa itu pemesanan dalam aplikasi?",
        vi: "Một lượt đặt chỗ trong ứng dụng là gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A booking is an Event with a time window, a branch, and a linked Facility; there is no separate reservation table. The event can also link a host employee, a customer, services, stock needs, and an attendee count. The Booking console shows those events as a day timeline and lets a host inspect, extend, end, or cancel one. Because it is an Event, the same record is visible in the Calendar and Events pages, not duplicated.",
            es: "Una reserva es un Evento con una ventana de tiempo, una sucursal y una Instalación vinculada; no hay una mesa de reserva separada. El evento también puede vincular un empleado anfitrión, un cliente, servicios, necesidades de stock y un recuento de asistentes. La consola de reservas muestra esos eventos como un cronograma diario y permite al anfitrión inspeccionar, extender, finalizar o cancelar uno. Debido a que es un evento, el mismo registro es visible en las páginas Calendario y Eventos, no duplicado.",
            fr: "Une réservation est un événement avec une fenêtre temporelle, une succursale et une facilité liée; il n'y a pas de table de réservation séparée. L'événement peut également relier un employé hôte, un client, des services, des besoins en actions et un nombre de participants. La console de réservation affiche ces événements comme une chronologie de jour et permet à un hôte d'inspecter, de prolonger, de terminer ou d'annuler un événement. Parce qu'il s'agit d'un événement, le même enregistrement est visible dans les pages Calendrier et Événements, pas dupliqué.",
            id: "Sebuah pemesanan adalah Event dengan jendela waktu, cabang, dan Fasilitas terkait; tidak ada meja reservasi terpisah. Acara ini juga dapat menghubungkan karyawan tuan rumah, pelanggan, layanan, kebutuhan saham, dan jumlah peserta. Konsol Booking menunjukkan peristiwa-peristiwa sebagai timeline hari dan memungkinkan pemeriksaan host, memperpanjang, akhir, atau membatalkan satu. Karena ini adalah sebuah Event, catatan yang sama terlihat dalam halaman Kalender dan Acara, tidak digandakan.",
            vi: "Lượt đặt chỗ là một Sự kiện có khung giờ, chi nhánh và Cơ sở vật chất được liên kết; không có bảng đặt chỗ riêng. Sự kiện cũng có thể liên kết nhân viên chủ trì, khách hàng, dịch vụ, nhu cầu tồn và số người tham dự. Màn hình Booking hiển thị các sự kiện đó theo dòng thời gian trong ngày và cho lễ tân xem, gia hạn, kết thúc hoặc hủy. Vì là Sự kiện, cùng bản ghi xuất hiện trong Lịch và Sự kiện, không bị nhân bản."
          }
        }
      ]
    },
    {
      slug: "create-reservation",
      question: {
        en: "How do I create a reservation?",
        es: "¿Cómo creo una reserva?",
        fr: "Comment créer une réservation ?",
        id: "Bagaimana cara membuat reservasi?",
        vi: "Làm sao tạo một lượt đặt chỗ?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Booking for the branch, then use the Instant Reservation form: enter a name, choose a real facility, optionally choose a host and search for a customer, then set the start and end times. Confirm & Lock Booking creates the event and its links in one step. You can also start from 15-Min Quick Room to prefill a short slot, or click an empty calendar slot on the Events board to open a prefilled create form.",
            es: "Abra Reservas para la sucursal, luego use el formulario de Reserva instantánea: ingrese un nombre, elija una instalación real, opcionalmente elija un anfitrión y busque un cliente, luego establezca las horas de inicio y finalización. Confirmar y bloquear reserva crea el evento y sus enlaces en un solo paso. También puede comenzar desde la Sala rápida de 15 minutos para completar previamente un espacio corto, o hacer clic en un espacio vacío del calendario en el tablero de Eventos para abrir un formulario de creación precargado.",
            fr: "Ouvrez la réservation pour la succursale, puis utilisez le formulaire de réservation instantanée : saisissez un nom, choisissez une véritable installation, choisissez en option un hôte et recherchez un client, puis définissez les heures de début et de fin. Confirmer & Lock Booking crée l'événement et ses liens en une seule étape. Vous pouvez également commencer à partir de 15-Min Quick Room pour préremplir une fente courte, ou cliquez sur une fente de calendrier vide sur le tableau des événements pour ouvrir un formulaire de création prérempli.",
            id: "Open Booking for the branch, then use the Instant Reservation form: enter a name, choose a real fasility, opsional choose a host and search for a customer, then set the start and end times. Konfirmasi & Lock Booking menciptakan acara dan link-nya dalam satu langkah. Anda juga dapat memulai dari Ruang Cepat 15- Min untuk memprefill slot pendek, atau klik slot kalender kosong pada papan Kejadian untuk membuka bentuk pembuatan yang sudah diisi.",
            vi: "Mở Booking cho chi nhánh, sau đó dùng biểu mẫu Đặt chỗ nhanh: nhập tên, chọn cơ sở vật chất thật, tùy chọn người chủ trì và tìm khách hàng, rồi đặt giờ bắt đầu và kết thúc. Confirm & Lock Booking tạo sự kiện và các liên kết trong một bước. Bạn cũng có thể bắt đầu từ 15-Min Quick Room để điền sẵn khung ngắn, hoặc bấm một ô trống trên bảng Sự kiện để mở biểu mẫu tạo đã điền sẵn."
          }
        }
      ]
    },
    {
      slug: "prevent-double-booking",
      question: {
        en: "How does the app prevent double bookings?",
        es: "¿Cómo evita la aplicación las reservas dobles?",
        fr: "Comment l'application empêche-t-elle les doubles réservations ?",
        id: "Bagaimana aplikasi mencegah booking ganda?",
        vi: "Ứng dụng chống đặt trùng như thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The Booking console checks for another non-cancelled, non-completed booking of the same facility whose time overlaps the new range. It locks the facility row during the check and refuses the save with an error that names the facility and the conflicting time. Back-to-back bookings are allowed because their ranges only touch, they do not overlap. The Calendar and Events CRUD pages are deliberately looser: they warn about an overlap but allow the save, so use the Booking console for front-desk reservations.",
            es: "La consola de reservas busca otra reserva no cancelada ni completada del mismo establecimiento cuyo horario se superponga al nuevo rango. Bloquea la fila de la instalación durante la verificación y rechaza guardar con un error que nombra la instalación y la hora en conflicto. Se permiten reservas consecutivas porque sus rangos solo se tocan, no se superponen. Las páginas CRUD de Calendario y Eventos son deliberadamente más flexibles: advierten sobre una superposición pero permiten guardar, así que use la consola de reservas para reservas en la recepción.",
            fr: "La console de réservation vérifie une autre réservation non annulée et non complétée de la même installation dont le temps chevauche la nouvelle gamme. Il verrouille la ligne de l'installation pendant la vérification et refuse l'enregistrement avec une erreur qui nomme l'installation et le temps de conflit. Les réservations aller-retour sont autorisées parce que leurs gammes ne touchent que, elles ne se chevauchent pas. Les pages Calendrier et Événements CRUD sont délibérément plus lâches : elles mettent en garde contre un chevauchement mais permettent l'enregistrement, alors utilisez la console de réservation pour les réservations en première ligne.",
            id: "Pemeriksaan konsol Booking untuk yang lain tidak-dibatalkan, tidak selesai pemesanan fasilitas yang sama yang waktu tumpang tindih kisaran baru. Ini mengunci fasilitas baris selama cek dan menolak menyimpan dengan kesalahan yang nama fasilitas dan waktu yang bertentangan. Booking belakang-belakang diperbolehkan karena berkisar mereka hanya menyentuh, mereka tidak tumpang tindih. Halaman Kalender dan Acara CRUD dengan sengaja longgar: mereka memperingatkan tentang tumpang tindih tapi mengijinkan menyimpan, jadi gunakan konsol Booking untuk pemesanan depan meja.",
            vi: "Màn hình Booking kiểm tra một lượt đặt khác chưa hủy, chưa hoàn tất của cùng cơ sở vật chất có thời gian chồng lấn với khung mới. Hệ thống khóa dòng cơ sở vật chất trong lúc kiểm tra và từ chối lưu kèm lỗi nêu rõ cơ sở vật chất và thời gian xung đột. Đặt nối tiếp được phép vì hai khung chỉ chạm nhau, không chồng lấn. Trang Lịch và Sự kiện cố ý lỏng hơn: có cảnh báo chồng lấn nhưng vẫn cho lưu, nên hãy dùng màn hình Booking cho việc đặt chỗ tại quầy."
          }
        }
      ]
    },
    {
      slug: "back-to-back-bookings",
      question: {
        en: "Can bookings be back-to-back?",
        es: "¿Las reservas pueden ser consecutivas?",
        fr: "Les réservations peuvent-elles être de retour en arrière ?",
        id: "Bisakah booking menjadi back-to-back?",
        vi: "Có thể đặt chỗ nối tiếp nhau không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Yes. A booking that starts exactly when the previous one ends is allowed; the conflict rule is a true overlap, not a touch. This lets a room move from one meeting to the next without an artificial gap. The inspector and timeline show both bookings, and Extend will refuse if the extra 30 minutes would run into the next booking.",
            es: "Sí. Se permite una reserva que comienza exactamente cuando finaliza la anterior; la regla del conflicto es una verdadera superposición, no un toque. Esto permite que una sala pase de una reunión a la siguiente sin espacios artificiales. El inspector y el cronograma muestran ambas reservas, y Extend se negará si los 30 minutos adicionales transcurren hasta la siguiente reserva.",
            fr: "Oui. Une réservation qui commence exactement quand la précédente se termine est autorisée; la règle de conflit est un véritable chevauchement, pas une touche. Cela permet à une pièce de passer d'une réunion à l'autre sans espace artificiel. L'inspecteur et la chronologie montrent les deux réservations, et Extend refusera si les 30 minutes supplémentaires se présenteraient à la prochaine réservation.",
            id: "Ya. Sebuah pemesanan yang dimulai tepat ketika yang sebelumnya berakhir diperbolehkan; aturan konflik adalah tumpang tindih benar, tidak menyentuh. Ini memungkinkan sebuah ruangan bergerak dari satu pertemuan ke yang berikutnya tanpa celah buatan. Inspektur dan timeline menunjukkan keduanya booking, dan Extent akan menolak jika tambahan 30 menit akan berjalan ke pemesanan berikutnya.",
            vi: "Có. Lượt đặt bắt đầu đúng lúc lượt trước kết thúc vẫn được phép; quy tắc xung đột là chồng lấn thật, không phải chạm mép. Nhờ vậy một phòng có thể chuyển từ cuộc họp này sang cuộc họp tiếp theo mà không cần khoảng trống nhân tạo. Bảng xem và dòng thời gian hiển thị cả hai lượt, và Gia hạn sẽ từ chối nếu thêm 30 phút chạy vào lượt kế tiếp."
          }
        }
      ]
    },
    {
      slug: "extend-end-cancel-booking",
      question: {
        en: "How do I extend, end, or cancel a booking?",
        es: "¿Cómo extiendo, finalizo o cancelo una reserva?",
        fr: "Comment puis-je prolonger, terminer ou annuler une réservation?",
        id: "Bagaimana cara memperpanjang, akhir, atau membatalkan pemesanan?",
        vi: "Làm sao gia hạn, kết thúc hoặc hủy một lượt đặt chỗ?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Select the booking on the timeline to open the inspector. Extend +30m moves the end time and checks the next booking; End & release marks the booking done and frees the space, ending it at the current time when it is in progress; Cancel asks for confirmation and then cancels the event. All three act on the same event the timeline shows, so the inspector and the block never tell different stories.",
            es: "Seleccione la reserva en la línea de tiempo para abrir el inspector. Ampliar +30m mueve la hora de finalización y comprueba la siguiente reserva; Finalizar y liberar marca la reserva como realizada y libera el espacio, finalizándola en el momento actual cuando está en curso; Cancelar solicita confirmación y luego cancela el evento. Los tres actúan sobre el mismo evento que muestra la línea de tiempo, por lo que el inspector y el bloque nunca cuentan historias diferentes.",
            fr: "Sélectionnez la réservation sur le calendrier pour ouvrir l'inspecteur. Étendre +30m déplace l'heure de fin et vérifie la prochaine réservation; Fin & release marque la réservation faite et libère l'espace, la terminant au moment actuel où il est en cours; Annuler demande de confirmation puis annule l'événement. Tous les trois agissent sur le même événement que la chronologie montre, de sorte que l'inspecteur et le bloc ne racontent jamais des histoires différentes.",
            id: "Pilih pemesanan pada timeline untuk membuka inspektur. Extend + 30m moves the end time and checks the next booking; Akhir & rilis menandai pemesanan selesai dan membebaskan ruang, mengakhirinya pada saat ini ketika sedang berlangsung; Batal meminta konfirmasi dan kemudian membatalkan acara. Ketiga aksi dalam peristiwa yang sama yang ditunjukkan garis waktu, sehingga inspektur dan blok tidak pernah menceritakan cerita yang berbeda.",
            vi: "Chọn lượt đặt trên dòng thời gian để mở bảng xem. Gia hạn +30 phút đẩy giờ kết thúc và kiểm tra lượt kế tiếp; Kết thúc & giải phóng đánh dấu lượt đặt hoàn tất và trả không gian, kết thúc tại thời điểm hiện tại nếu đang diễn ra; Hủy sẽ yêu cầu xác nhận rồi hủy sự kiện. Cả ba thao tác trên cùng sự kiện mà dòng thời gian hiển thị, nên bảng xem và khối đặt chỗ không bao giờ nói khác nhau."
          }
        }
      ]
    },
    {
      slug: "booking-day-window",
      question: {
        en: "Why does the timeline use 08:00–18:00, and how do I see after-hours bookings?",
        es: "¿Por qué el cronograma utiliza de 08:00 a 18:00 y cómo veo las reservas fuera del horario de atención?",
        fr: "Pourquoi la chronologie utilise-t-elle 08:00–18:00, et comment puis-je voir les réservations après les heures?",
        id: "Mengapa timeline menggunakan 08: 00-18: 00, dan bagaimana saya melihat setelah-jam booking?",
        vi: "Vì sao dòng thời gian dùng 08:00–18:00 và làm sao xem lượt đặt ngoài giờ?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The 08:00–18:00 grid is a fixed, labelled day window, not your branch's real opening hours. A booking outside it is not hidden: the timeline shows a tag such as “1 booking outside this window” with the time, and clicking the tag selects that booking in the inspector. Real branch opening hours are not modelled yet, so the window is a display convenience rather than a booking restriction.",
            es: "La cuadrícula de 08:00 a 18:00 es una ventana de día fija y etiquetada, no el horario de apertura real de su sucursal. Una reserva fuera de esta ventana no está oculta: la línea de tiempo muestra una etiqueta como \"1 reserva fuera de esta ventana\" con la hora, y al hacer clic en la etiqueta se selecciona esa reserva en el inspector. Los horarios reales de apertura de las sucursales aún no están modelados, por lo que la ventana es una conveniencia de visualización en lugar de una restricción de reserva.",
            fr: "La grille de 08:00–18:00 est une fenêtre fixe, marquée jour, pas les heures d'ouverture réelles de votre branche. Une réservation à l'extérieur n'est pas cachée : la timeline affiche une balise telle que la réservation à l'extérieur de cette fenêtre avec l'heure, et cliquer sur la balise sélectionne cette réservation dans l'inspecteur. Les heures réelles d'ouverture des succursales ne sont pas encore modélisées, de sorte que la fenêtre est une commodité d'affichage plutôt qu'une restriction de réservation.",
            id: "Jam 08: 00-18 adalah jam pembukaan yang tetap, ditandai hari, bukan cabang Anda yang nyata. Sebuah pemesanan di luar itu tidak tersembunyi: timeline menunjukkan tag seperti \"1 pemesanan di luar jendela ini\" dengan waktu, dan mengklik tag memilih yang pemesanan dalam inspektur. Jam pembukaan cabang sebenarnya belum dimodifikasi, sehingga jendela adalah sebuah kenyamanan tampilan daripada pembatasan pemesanan.",
            vi: "Khung 08:00–18:00 là cửa sổ hiển thị cố định có nhãn, không phải giờ mở cửa thật của chi nhánh. Lượt đặt ngoài khung không bị ẩn: dòng thời gian hiện thẻ như “1 lượt đặt ngoài khung này” kèm thời gian, và bấm thẻ sẽ chọn lượt đó trong bảng xem. Giờ mở cửa thật của chi nhánh chưa được mô hình hóa, nên khung này chỉ là tiện ích hiển thị, không phải giới hạn đặt chỗ."
          }
        }
      ]
    },
    {
      slug: "booking-versus-events",
      question: {
        en: "What is the difference between Booking and the Calendar/Events pages, and why did an overlapping Event save?",
        es: "¿Cuál es la diferencia entre las páginas de Reservas y Calendario/Eventos, y por qué se guardó un evento superpuesto?",
        fr: "Quelle est la différence entre la réservation et les pages Calendrier/Événements, et pourquoi un événement qui se chevauche a-t-il été enregistré?",
        id: "Apa perbedaan antara Booking dan halaman Calendar / Events, dan mengapa acara tumpang tindih menyimpan?",
        vi: "Booking khác Lịch/Sự kiện thế nào và vì sao một Sự kiện chồng lấn vẫn lưu được?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The Booking console is the front-desk reservation flow: it checks conflicts, locks the facility, and blocks an overlap. Calendar and Events are the general scheduling surfaces: they show the same events, let you create any event, and follow the warn-but-allow contract. They warn when a facility or host already has something in that window, but they save unless a real validation fails. If two records must never overlap, create or move them from Booking.",
            es: "La consola de reservas es el flujo de reservas de la recepción: comprueba los conflictos, bloquea las instalaciones y bloquea las superposiciones. Calendario y Eventos son las superficies de programación generales: muestran los mismos eventos, le permiten crear cualquier evento y siguen el contrato de advertir pero permitir. Advierten cuando una instalación o host ya tiene algo en esa ventana, pero guardan a menos que falle una validación real. Si dos registros nunca deben superponerse, créelos o muévalos desde Booking.",
            fr: "La console de réservation est le flux de réservation front-desk : elle vérifie les conflits, verrouille l'installation et bloque un chevauchement. Le calendrier et les événements sont les surfaces de programmation générale : ils montrent les mêmes événements, vous permettent de créer n'importe quel événement et de suivre le contrat d'avertissement mais d'autorisation. Ils avertissent quand une installation ou un hôte a déjà quelque chose dans cette fenêtre, mais ils économisent à moins qu'une vraie validation échoue. Si deux enregistrements ne doivent jamais se chevaucher, créer ou déplacer de Réservation.",
            id: "Konsol Booking adalah aliran pemesanan depan meja: memeriksa konflik, mengunci fasilitas, dan memblokir tumpang tindih. Kalender dan Acara adalah permukaan penjadwalan umum: mereka menampilkan kejadian yang sama, membiarkan Anda membuat acara apapun, dan mengikuti perang-tapi-memungkinkan kontrak. Mereka memperingatkan ketika fasilitas atau host sudah memiliki sesuatu di jendela itu, tetapi mereka menyimpan kecuali validasi nyata gagal. Jika dua catatan tidak boleh tumpang tindih, membuat atau memindahkannya dari Booking.",
            vi: "Màn hình Booking là luồng đặt chỗ tại quầy: kiểm tra xung đột, khóa cơ sở vật chất và chặn chồng lấn. Lịch và Sự kiện là bề mặt lập lịch chung: hiển thị cùng các sự kiện, cho tạo bất kỳ sự kiện nào và theo cơ chế cảnh báo nhưng vẫn cho lưu. Chúng cảnh báo khi cơ sở vật chất hoặc người chủ trì đã có việc trong khung đó, nhưng vẫn lưu trừ khi kiểm tra thật thất bại. Nếu hai bản ghi không được chồng lấn, hãy tạo hoặc di chuyển chúng từ Booking."
          }
        }
      ]
    },
    {
      slug: "recurring-bookings-deposits",
      status: "planned",
      question: {
        en: "Can I create recurring bookings or take a deposit?",
        es: "¿Puedo crear reservas recurrentes o realizar un depósito?",
        fr: "Puis-je créer des réservations récurrentes ou prendre un dépôt ?",
        id: "Dapatkah saya membuat booking berulang atau mengambil deposit?",
        vi: "Có thể tạo đặt chỗ định kỳ hoặc thu tiền cọc không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Not yet. The Booking console creates one reservation at a time; it does not collect a deposit or payment, and there is no recurrence rule. Create each occurrence manually, and record any money in POS if you need a payment trail. Recurring series would need a recurrence model, and deposits would need a payment step tied to the booking. Both are tracked in the backlog and this answer will change when they ship.",
            es: "Todavía no. La consola de reservas crea una reserva a la vez; no cobra depósito ni pago y no existe una regla de recurrencia. Cree cada ocurrencia manualmente y registre el dinero en POS si necesita un seguimiento de pago. Las series recurrentes necesitarían un modelo de recurrencia y los depósitos necesitarían un paso de pago vinculado a la reserva. Se realiza un seguimiento de ambos en el trabajo pendiente y esta respuesta cambiará cuando se envíen.",
            fr: "Pas encore. La console de réservation crée une réservation à la fois; elle ne perçoit pas de dépôt ou de paiement, et il n'y a pas de règle de récurrence. Créez chaque événement manuellement, et enregistrez tout argent dans POS si vous avez besoin d'une piste de paiement. Les séries récurrentes auraient besoin d'un modèle de récurrence, et les dépôts auraient besoin d'une étape de paiement liée à la réservation. Les deux sont suivis dans l'arriéré et cette réponse changera quand ils expédieront.",
            id: "Belum. Konsol Booking menciptakan satu pemesanan pada satu waktu; tidak mengumpulkan deposit atau pembayaran, dan tidak ada aturan rekursi. Buat setiap kejadian secara manual, dan rekam semua uang dalam POS jika anda memerlukan jejak pembayaran. Rekring seri akan membutuhkan model berulang, dan deposito akan membutuhkan langkah pembayaran terikat dengan pemesanan. Keduanya dilacak di backlog dan jawaban ini akan berubah ketika mereka kapal.",
            vi: "Chưa hỗ trợ. Màn hình Booking tạo từng lượt đặt một; không thu tiền cọc hoặc thanh toán, và không có quy tắc lặp. Hãy tạo từng lượt thủ công, và ghi nhận tiền trong POS nếu cần dấu vết thanh toán. Đặt chỗ định kỳ sẽ cần mô hình lặp, còn tiền cọc sẽ cần bước thanh toán gắn với lượt đặt. Cả hai đang được ghi trong backlog và câu trả lời này sẽ thay đổi khi ra mắt."
          }
        }
      ]
    }
  ]
}
