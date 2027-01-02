export default {
  key: "store_manager",
  icon: "storefront",
  title: {
    en: "Store Manager",
    vi: "Quản lý cửa hàng",
    es: "Gerente de tienda",
    fr: "Responsable de magasin",
    id: "Manajer Toko"
  },
  questions: [
    {
      slug: "what-store-manager-shows",
      question: {
        en: "What does Store Manager show?",
        vi: "Quản lý cửa hàng hiển thị những gì?",
        es: "¿Qué muestra Store Manager?",
        fr: "Que montre Store Manager?",
        id: "Apa yang Manajer Toko tunjukkan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Store Manager is the branch command screen for one retail day. It answers four questions at a glance: how much have we sold, what still has to be handed to a customer, what is nearly empty on the shelf, and who is working. It also holds the shift close and the shelf replenishment actions, while payment, void, and warehouse counting stay on POS and Inventory.",
            vi: "Quản lý cửa hàng là màn hình chỉ huy chi nhánh cho một ngày bán lẻ. Trang trả lời bốn câu hỏi trong nháy mắt: đã bán được bao nhiêu, còn phải trao cho khách những gì, kệ hàng nào gần hết và ai đang làm việc. Trang cũng chứa việc đóng ca và bổ sung kệ, còn thanh toán, hủy và kiểm kê kho vẫn ở POS và Inventory.",
            es: "Store Manager es la pantalla de comando de sucursal durante un día de venta minorista. Responde a cuatro preguntas de un vistazo: cuánto hemos vendido, qué queda por entregar a un cliente, qué está casi vacío en el lineal y quién está trabajando. También mantiene el cierre de turno y las acciones de reabastecimiento de estantes, mientras que el pago, la anulación y el conteo de almacén permanecen en POS e Inventario.",
            fr: "Store Manager est l'écran de commande de branche pour une journée de vente au détail. Il répond à quatre questions en un coup d'oeil : combien nous avons vendu, ce qui doit encore être remis à un client, ce qui est presque vide sur l'étagère, et qui travaille. Elle maintient également le poste à proximité et les mesures de reconstitution des étagères, tandis que le paiement, le vide et le comptage des entrepôts restent sur les points de vente et les stocks.",
            id: "Manajer Toko adalah layar perintah cabang untuk satu hari ritel. Ini menjawab empat pertanyaan sekilas: berapa banyak yang telah kita jual, apa yang masih harus diserahkan kepada pelanggan, apa yang hampir kosong di rak, dan siapa yang bekerja. Hal ini juga memegang pergeseran dekat dan tindakan pengisian rak, sementara pembayaran, kekosongan, dan gudang menghitung tetap pada POS dan Inventory."
          }
        }
      ]
    },
    {
      slug: "store-manager-kpis",
      question: {
        en: "How are gross sales, cashiers, and on-duty staff calculated?",
        vi: "Doanh thu gộp, thu ngân và nhân sự đang trực được tính thế nào?",
        es: "¿Cómo se calculan las ventas brutas, los cajeros y el personal de servicio?",
        fr: "Comment les ventes brutes, les caissiers et le personnel en service sont-ils calculés?",
        id: "Bagaimana penjualan kotor, kasir, dan staf tugas dihitung?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Gross sales is the sum of paid invoice totals for the branch's calendar day, including tax and order-level adjustments; the comparison uses the same formula for the previous day and stays blank when yesterday had no sales. Cashiers are the distinct employees credited with at least one paid order that day. On duty counts employees checked in on a scheduled shift covering now, excluding approved leave; the shift chip names the real scheduled shift or says none is scheduled.",
            vi: "Doanh thu gộp là tổng hóa đơn đã thanh toán trong ngày lịch của chi nhánh, gồm thuế và điều chỉnh cấp đơn; phần so sánh dùng cùng công thức cho ngày trước và để trống nếu hôm qua không có bán hàng. Thu ngân là các nhân viên khác nhau được ghi nhận ít nhất một đơn đã thanh toán trong ngày. Đang trực đếm nhân viên đã chấm công trong ca đã lên lịch phủ thời điểm hiện tại, trừ nghỉ phép đã duyệt; nhãn ca ghi tên ca thật hoặc báo chưa có ca.",
            es: "Las ventas brutas son la suma de los totales de las facturas pagadas para el día calendario de la sucursal, incluidos los impuestos y los ajustes a nivel de pedido; la comparación utiliza la misma fórmula del día anterior y queda en blanco cuando ayer no hubo ventas. Los cajeros son los distintos empleados a los que se les acredita al menos un pedido pagado ese día. En servicio cuenta a los empleados que se registraron en un turno programado que cubre ahora, excluyendo las licencias aprobadas; el chip de turno nombra el turno programado real o dice que no hay ninguno programado.",
            fr: "Les ventes brutes sont la somme des totaux des factures payées pour le jour civil de la succursale, y compris les ajustements de taxe et de niveau de commande; la comparaison utilise la même formule pour la journée précédente et reste en blanc quand hier n'avait pas de ventes. Les caissiers sont les employés distincts crédités d'au moins une commande payée ce jour-là. En service, le nombre d'employés a été vérifié lors d'un quart de travail prévu pour le moment, à l'exclusion des congés approuvés.",
            id: "Penjualan kotor adalah jumlah total faktur yang dibayar untuk hari kalender cabang, termasuk pajak dan penyesuaian tingkat; perbandingan menggunakan rumus yang sama untuk hari sebelumnya dan tetap kosong ketika kemarin tidak memiliki penjualan. Kasir adalah karyawan yang berbeda dikreditkan dengan setidaknya satu pesanan yang dibayar hari itu. Saat tugas menghitung karyawan diperiksa pada pergeseran yang dijadwalkan meliputi sekarang, termasuk cuti yang disetujui; nama chip shift yang sebenarnya atau mengatakan tidak ada jadwal."
          }
        }
      ]
    },
    {
      slug: "fulfilment-queue",
      question: {
        en: "How do I mark an order ready and hand it over?",
        vi: "Làm sao đánh dấu đơn sẵn sàng và bàn giao?",
        es: "¿Cómo marco un pedido como listo y lo entrego?",
        fr: "Comment marquer un ordre prêt et le remettre ?",
        id: "Bagaimana saya menandai perintah siap dan menyerahkannya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use the fulfilment queue on Store Manager: filter by all open, click and collect, local delivery, or completed, and search by order code, customer, channel, or status. Mark ready stores the fulfilment status ready; Hand over stores handed over with a timestamp and removes the order from the open queue. The completed tab keeps what was handed over for the selected day. The queue loads 50 rows at a time from the server, so search works on the whole day's set, not only the visible page.",
            vi: "Dùng hàng đợi bàn giao trên Quản lý cửa hàng: lọc theo tất cả đơn mở, đặt và nhận, giao hàng hoặc đã hoàn tất; tìm theo mã đơn, khách hàng, kênh hoặc trạng thái. Đánh dấu sẵn sàng lưu trạng thái bàn giao là sẵn sàng; Bàn giao lưu trạng thái đã bàn giao kèm thời gian và bỏ đơn khỏi hàng đợi mở. Tab đã hoàn tất giữ các đơn đã bàn giao trong ngày đã chọn. Hàng đợi tải 50 dòng mỗi lần từ máy chủ, nên tìm kiếm áp dụng cho toàn bộ đơn trong ngày, không chỉ trang đang thấy.",
            es: "Utilice la cola de cumplimiento en Store Manager: filtre por todos los abiertos, haga clic y recoja, entrega local o completado, y busque por código de pedido, cliente, canal o estado. Marcar listo almacena el estado de cumplimiento listo; Entrega las tiendas entregadas con una marca de tiempo y elimina el pedido de la cola abierta. La pestaña completado guarda lo entregado para el día seleccionado. La cola carga 50 filas a la vez desde el servidor, por lo que la búsqueda funciona en todo el conjunto del día, no solo en la página visible.",
            fr: "Utilisez la file d'attente d'exécution sur Store Manager: filtrez par tous ouverts, cliquez et collectez, livraison locale ou terminée, et recherchez par code de commande, client, canal ou statut. Marquer ready stocke l'état de réalisation prêt; Remettez les magasins remis avec un horodatage et supprime la commande de la file d'attente ouverte. L'onglet rempli conserve ce qui a été remis pour la journée sélectionnée. La file d'attente charge 50 lignes à la fois du serveur, donc la recherche fonctionne sur l'ensemble de la journée, pas seulement la page visible.",
            id: "Gunakan antrian fulfilment pada Manajer Toko: filter dengan semua terbuka, klik dan kumpulkan, pengiriman lokal, atau selesai, dan cari dengan urutan kode, pelanggan, saluran, atau status. Tandai siap menyimpan status pemenuhan siap; Serahkan toko yang diserahkan dengan penanda waktu dan hapus urutan dari antrian terbuka. Tab yang selesai menyimpan apa yang diserahkan untuk hari yang dipilih. Antrian memuat 50 baris pada suatu waktu dari server, jadi pencarian bekerja di set sepanjang hari, tidak hanya halaman yang terlihat."
          }
        }
      ]
    },
    {
      slug: "hand-over-unpaid-order",
      question: {
        en: "Why can’t I hand over an unpaid order?",
        vi: "Vì sao không thể bàn giao đơn chưa thanh toán?",
        es: "¿Por qué no puedo entregar un pedido impago?",
        fr: "Pourquoi ne puis-je pas remettre une commande impayée ?",
        id: "Kenapa aku tidak bisa menyerahkan pesanan yang belum dibayar?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Handover means goods leave the branch, so the app requires the invoice to be paid first. An unpaid order stays in the queue and can be marked ready, but the hand-over action will not complete until payment is recorded. Take the payment in POS, then return to the queue and hand it over. This prevents stock leaving without a matching payment and keeps gross sales and handed-over orders consistent.",
            vi: "Bàn giao nghĩa là hàng rời chi nhánh, nên ứng dụng yêu cầu hóa đơn được thanh toán trước. Đơn chưa thanh toán vẫn ở hàng đợi và có thể đánh dấu sẵn sàng, nhưng thao tác bàn giao sẽ không hoàn tất cho đến khi có thanh toán. Hãy thu tiền ở POS, rồi quay lại hàng đợi để bàn giao. Điều này ngăn hàng rời đi mà không có khoản thanh toán tương ứng và giữ doanh thu gộp khớp với đơn đã bàn giao.",
            es: "La entrega significa que los bienes salen de la sucursal, por lo que la aplicación requiere que primero se pague la factura. Un pedido impago permanece en la cola y se puede marcar como listo, pero la acción de entrega no se completará hasta que se registre el pago. Toma el pago en TPV, luego regresa a la cola y entrégalo. Esto evita que el stock salga sin un pago correspondiente y mantiene constantes las ventas brutas y los pedidos entregados.",
            fr: "La remise signifie que les marchandises quittent la succursale, de sorte que l'application exige que la facture soit payée en premier. Un ordre impayé reste dans la file d'attente et peut être marqué prêt, mais l'action de transfert ne sera pas terminée avant que le paiement soit enregistré. Prenez le paiement en POS, puis retournez à la file d'attente et remettez-le. Cela empêche le départ des stocks sans paiement assorti et maintient la cohérence des ventes brutes et des commandes remises.",
            id: "Handover berarti barang meninggalkan cabang, sehingga aplikasi membutuhkan faktur untuk dibayar pertama. Urutan tidak dibayar tetap dalam antrian dan dapat ditandai siap, tetapi tindakan hand-over tidak akan selesai sampai pembayaran dicatat. Ambil pembayaran dalam POS, kemudian kembali ke antrian dan menyerahkannya. Hal ini mencegah meninggalkan stok tanpa pembayaran yang cocok dan menyimpan penjualan kotor dan penyerahan perintah secara konsisten."
          }
        }
      ]
    },
    {
      slug: "shelf-replenishment",
      question: {
        en: "How does shelf replenishment create a transfer or purchase?",
        vi: "Bổ sung kệ tạo phiếu chuyển kho hoặc mua hàng thế nào?",
        es: "¿Cómo la reposición de estanterías genera una transferencia o una compra?",
        fr: "Comment la reconstitution des étagères crée-t-elle un transfert ou un achat?",
        id: "Bagaimana mengisi rak membuat transfer atau pembelian?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The Shelf replenishment table lists branch stock rows at or below their reorder point, with the warehouse availability beside each one. The floor action opens a sheet where you enter a quantity and choose a source warehouse for a transfer or a supplier for a purchase, then confirm explicitly. The app creates the document once and shows its code in the Stage column; pressing the action again opens that same document instead of creating a duplicate.",
            vi: "Bảng Bổ sung kệ liệt kê các dòng tồn của chi nhánh ở hoặc dưới điểm đặt hàng lại, kèm lượng khả dụng ở kho bên cạnh. Thao tác trên kệ mở một bảng để nhập số lượng và chọn kho nguồn cho phiếu chuyển hoặc nhà cung cấp cho đơn mua, rồi xác nhận rõ ràng. Ứng dụng tạo chứng từ một lần và hiện mã ở cột Giai đoạn; bấm lại sẽ mở đúng chứng từ đó thay vì tạo trùng.",
            es: "La tabla de reabastecimiento de estantes enumera las filas de existencias de las sucursales en o debajo de su punto de reorden, con la disponibilidad del almacén al lado de cada una. La acción de piso abre una hoja donde ingresa una cantidad y elige un almacén de origen para una transferencia o un proveedor para una compra, luego confirma explícitamente. La aplicación crea el documento una vez y muestra su código en la columna Etapa; Al presionar la acción nuevamente se abre ese mismo documento en lugar de crear un duplicado.",
            fr: "Le tableau de réapprovisionnement de la plate-forme énumère les rangées de stocks des succursales à leur point de réordre ou en dessous, avec la disponibilité de l'entrepôt à côté de chacune d'elles. L'action de plancher ouvre une feuille où vous entrez une quantité et choisissez un entrepôt source pour un transfert ou un fournisseur pour un achat, puis confirmez explicitement. L'application crée le document une fois et affiche son code dans la colonne Stage; appuyer sur l'action ouvre à nouveau ce même document au lieu de créer un duplicata.",
            id: "Tabel pengisian Shelf daftar baris stok cabang di atau di bawah titik urutan ulang mereka, dengan ketersediaan gudang di samping masing-masing. Aksi lantai membuka lembar di mana Anda memasukkan kuantitas dan memilih gudang sumber untuk transfer atau pemasok untuk pembelian, kemudian mengkonfirmasi secara eksplisit. Aplikasi ini menciptakan dokumen sekali dan menunjukkan kodenya di kolom panggung; menekan aksi lagi membuka dokumen yang sama daripada membuat duplikat."
          }
        }
      ]
    },
    {
      slug: "close-shift",
      question: {
        en: "How do I close a shift, and how is variance calculated?",
        vi: "Làm sao đóng ca và chênh lệch được tính thế nào?",
        es: "¿Cómo cierro un turno y cómo se calcula la variación?",
        fr: "Comment fermer un poste et comment calculer la variance?",
        id: "Bagaimana saya menutup pergeseran, dan bagaimana diperselisihkan dihitung?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Choose Close shift (today only), enter the opening float and the counted cash, and review the sheet: sales by tender, order count, discounts, tax, expected cash, still to hand over, shelf rows short, and checked-in staff. Expected cash is the float plus cash received minus change given; variance is counted cash minus expected cash and is computed, not typed. Save and close stores one close per branch and business date, and Print prints only the sheet.",
            vi: "Chọn Đóng ca (chỉ hôm nay), nhập tiền đầu ca và tiền mặt đã đếm, rồi xem lại bảng: doanh số theo phương thức, số đơn, giảm giá, thuế, tiền mặt dự kiến, còn phải bàn giao, số dòng kệ thiếu và nhân sự đã chấm công. Tiền mặt dự kiến là tiền đầu ca cộng tiền mặt nhận trừ tiền thừa; chênh lệch là tiền đếm trừ tiền dự kiến và được tính tự động, không nhập tay. Lưu và đóng lưu một bản cho mỗi chi nhánh và ngày làm việc, và In chỉ in bảng đó.",
            es: "Elija Cerrar turno (solo hoy), ingrese la flotación de apertura y el efectivo contado, y revise la hoja: ventas por licitación, recuento de pedidos, descuentos, impuestos, efectivo esperado, aún por entregar, filas de estantes cortas y personal registrado. El efectivo esperado es el capital flotante más el efectivo recibido menos el cambio dado; La variación se cuenta en efectivo menos el efectivo esperado y se calcula, no se escribe. Guardar y cerrar tiendas un cierre por sucursal y fecha comercial, e Imprimir imprime solo la hoja.",
            fr: "Choisissez Close shift (today only), entrez le flotteur d'ouverture et l'argent comptant compté, et examinez la feuille : ventes par appel d'offres, nombre de commandes, rabais, taxes, espèces attendues, encore à remettre, rangées d'étagères courtes et personnel d'enregistrement. L'encaisse prévue est le flotteur plus l'encaisse reçue moins la variation donnée; l'écart est compté l'encaisse moins l'encaisse prévue et est calculé, non dactylographié. Enregistrer et fermer les magasins une fermeture par branche et date d'affaires, et imprimer imprimer seulement la feuille.",
            id: "Pilih pergeseran tutup (hanya hari ini), masukkan float pembuka dan cacah tunai yang dihitung, dan ulas lembar: penjualan dengan tender, jumlah order, diskon, pajak, diharapkan uang tunai, masih untuk menyerahkan, baris rak pendek, dan checked-in staf. Diharapkan uang tunai adalah float plus cash diterima perubahan minus; variations dihitung tunai dikurangi diharapkan tunai dan dihitung, tidak diketik. Simpan dan tutup toko satu tutup per cabang dan tanggal bisnis, dan Cetak hanya cetakan lembar."
          }
        }
      ]
    },
    {
      slug: "past-shift-close",
      question: {
        en: "Can I view or edit a past shift close?",
        vi: "Có thể xem hoặc sửa bản đóng ca cũ không?",
        es: "¿Puedo ver o editar un cierre de turno anterior?",
        fr: "Puis-je visualiser ou modifier un quart de travail passé près?",
        id: "Dapatkah saya melihat atau mengedit sebuah pergeseran masa lalu menutup?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "You can view a saved past close read-only by choosing the date; the only action is View close report. You cannot edit it, because it is a stored snapshot of the shift's money and staffing. If a past date has no saved close, the shelf area says no snapshot was saved instead of pretending today's stock is history. Current-day close can be saved again if you need to correct it before the day ends.",
            vi: "Bạn có thể xem bản đóng ca cũ đã lưu ở chế độ chỉ đọc bằng cách chọn ngày; thao tác duy nhất là Xem báo cáo đóng ca. Không thể sửa vì đây là ảnh chụp đã lưu của tiền và nhân sự trong ca. Nếu ngày cũ chưa có bản đóng ca, phần kệ sẽ báo chưa lưu ảnh chụp thay vì giả vờ tồn kho hôm nay là lịch sử. Bản đóng ca hôm nay có thể lưu lại nếu cần sửa trước khi hết ngày.",
            es: "Puede ver un cierre pasado guardado de solo lectura eligiendo la fecha; la única acción es Ver informe de cierre. No puede editarlo porque es una instantánea almacenada del dinero y la dotación de personal del turno. Si una fecha pasada no tiene un cierre guardado, el área del estante dice que no se guardó ninguna instantánea en lugar de pretender que las existencias de hoy son historia. El cierre del día actual se puede guardar nuevamente si necesita corregirlo antes de que termine el día.",
            fr: "Vous pouvez voir un passé enregistré close en lecture seule en choisissant la date; la seule action est View close report. Vous ne pouvez pas le modifier, car il s'agit d'un instantané stocké de l'argent et de la dotation du poste. Si une date passée n'a pas été sauvée près, la zone de l'étagère dit qu'aucun instantané n'a été sauvé au lieu de prétendre que le stock d'aujourd'hui est l'histoire. La fermeture en cours peut être sauvegardée à nouveau si vous devez la corriger avant la fin de la journée.",
            id: "Anda dapat melihat read dekat yang disimpan masa lalu hanya dengan memilih tanggal; satu-satunya aksi adalah Lihat laporan penutup. Anda tidak dapat mengeditnya, karena ini adalah snapshot yang disimpan dari uang shift dan staf. Jika tanggal lalu tidak ada yang disimpan dekat, area rak mengatakan tidak ada snapshot disimpan bukannya berpura-pura saham hari ini adalah sejarah. Mata uang - hari dekat dapat disimpan lagi jika Anda perlu memperbaikinya sebelum hari berakhir."
          }
        }
      ]
    },
    {
      slug: "footfall-sensor",
      status: "planned",
      question: {
        en: "Why is there no footfall sensor?",
        vi: "Vì sao không có cảm biến lượng khách vào cửa?",
        es: "¿Por qué no hay sensor de pisadas?",
        fr: "Pourquoi n'y a-t-il pas de capteur de chute ?",
        id: "Mengapa tidak ada sensor kaki?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The app has no door-sensor integration, so it does not invent visitors, conversion, or dwell time. Store Manager shows one honest line: No door sensor, followed by the real count of distinct customers with a paid order that day. That buyer count is useful, but it is not the same as everyone who walked in. A sensor integration would be a hardware and data-ingestion project, tracked in the backlog.",
            vi: "Ứng dụng không tích hợp cảm biến cửa, nên không bịa số khách vào, tỷ lệ chuyển đổi hay thời gian dừng. Quản lý cửa hàng hiện một dòng trung thực: Không có cảm biến cửa, kèm số khách hàng khác nhau đã có đơn thanh toán trong ngày. Số người mua này hữu ích nhưng không giống số người đã bước vào. Tích hợp cảm biến sẽ là một dự án phần cứng và nhập dữ liệu, đang được ghi trong backlog.",
            es: "La aplicación no tiene integración de sensor de puerta, por lo que no inventa visitantes, conversiones ni tiempo de permanencia. El gerente de la tienda muestra una línea honesta: Sin sensor de puerta, seguida del recuento real de distintos clientes con un pedido pagado ese día. Ese recuento de compradores es útil, pero no es el mismo que el de todos los que entraron. Una integración de sensores sería un proyecto de hardware y de ingesta de datos, rastreado en el trabajo pendiente.",
            fr: "L'application n'a pas d'intégration porte-sensor, donc elle n'invente pas les visiteurs, la conversion ou le temps de séjour. Store Manager montre une ligne honnête: Pas de capteur de porte, suivi par le nombre réel de clients distincts avec une commande payée ce jour-là. Ce compte d'acheteur est utile, mais ce n'est pas la même chose que tous ceux qui sont entrés. Une intégration de capteurs serait un projet de matériel et d'intégration de données, suivi dans l'arriéré.",
            id: "Aplikasi ini tidak memiliki integrasi sensor pintu, sehingga tidak menemukan pengunjung, konversi, atau waktu istirahat. Manajer Toko menunjukkan satu baris jujur: Tidak ada sensor pintu, diikuti oleh jumlah nyata pelanggan yang berbeda dengan perintah yang dibayar hari itu. Pembeli itu berguna, tapi tidak sama dengan semua orang yang masuk. Integrasi sensor akan menjadi proyek perangkat keras dan data-gangguan, dilacak di backlog."
          }
        }
      ]
    }
  ]
}
