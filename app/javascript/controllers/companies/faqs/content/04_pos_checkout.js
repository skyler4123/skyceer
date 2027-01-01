export default {
  key: "pos_checkout",
  icon: "point_of_sale",
  title: {
    en: "POS & checkout",
    vi: "POS & thanh toán",
    es: "Punto de venta y pago",
    fr: "POS & checkout",
    id: "POS & keluar"
  },
  questions: [
    {
      slug: "pos-prerequisites",
      question: {
        en: "What must be enabled before a cashier can use POS?",
        vi: "Cần bật gì trước khi thu ngân dùng được POS?",
        es: "¿Qué se debe habilitar antes de que un cajero pueda usar POS?",
        fr: "Qu'est-ce qui doit être activé avant qu'un caissier puisse utiliser le POS?",
        id: "Apa yang harus diaktifkan sebelum kasir dapat menggunakan POS?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Three things must line up: the POS operation must be active at the branch, the cashier's role must be allowed by that operation, and at least one payment method must be active for the branch. The branch also needs products or services with selling prices, and a tax configuration if you charge tax. If the launch icon is disabled, the tooltip names the missing piece instead of failing silently.",
            vi: "Ba điều kiện phải khớp: vận hành POS phải đang hoạt động tại chi nhánh, vai trò của thu ngân phải được vận hành đó cho phép, và ít nhất một phương thức thanh toán phải đang hoạt động cho chi nhánh. Chi nhánh cũng cần sản phẩm hoặc dịch vụ có giá bán, và cấu hình thuế nếu bạn thu thuế. Nếu nút mở bị vô hiệu, chú thích sẽ nêu phần còn thiếu thay vì im lặng.",
            es: "Se deben alinear tres cosas: la operación POS debe estar activa en la sucursal, el rol del cajero debe estar permitido por esa operación y al menos un método de pago debe estar activo para la sucursal. La sucursal también necesita productos o servicios con precios de venta y una configuración de impuestos si cobra impuestos. Si el ícono de inicio está deshabilitado, la información sobre herramientas nombra la pieza que falta en lugar de fallar silenciosamente.",
            fr: "Trois choses doivent s'aligner : l'opération POS doit être active à la succursale, le rôle de la caisse doit être autorisé par cette opération, et au moins une méthode de paiement doit être active pour la succursale. La succursale a également besoin de produits ou de services avec des prix de vente, et une configuration fiscale si vous facturez la taxe. Si l'icône de lancement est désactivée, l'infobulle désigne la pièce manquante au lieu d'échouer silencieusement.",
            id: "Tiga hal harus berbaris: operasi POS harus aktif pada cabang, peran kasir harus diijinkan oleh operasi itu, dan setidaknya satu metode pembayaran harus aktif untuk cabang. Cabang juga membutuhkan produk atau jasa dengan harga jual, dan konfigurasi pajak jika Anda mengisi pajak. Bila ikon peluncuran dinonaktifkan, tooltip menamakan bagian yang hilang daripada gagal secara diam-diam."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Operations", vi: "Mở Vận hành" }, path: "company_operations_path" },
            { label: { en: "Open Payment Methods", vi: "Mở Phương thức thanh toán" }, path: "company_payment_method_appointments_path" }
          ]
        }
      ]
    },
    {
      slug: "start-sale-and-scan",
      question: {
        en: "How do I start a sale, scan a barcode, and add a product or service?",
        vi: "Làm sao bắt đầu bán, quét mã vạch và thêm sản phẩm hoặc dịch vụ?",
        es: "¿Cómo inicio una venta, escaneo un código de barras y agrego un producto o servicio?",
        fr: "Comment commencer une vente, scanner un code-barres et ajouter un produit ou un service ?",
        id: "Bagaimana cara memulai penjualan, memindai barcode, dan menambahkan produk atau jasa?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open POS from Operations, then use the search field at the top of the catalog: it doubles as the barcode input, and F1 focuses it. Type a name or code to search, or scan an exact product code to add one unit immediately. You can also click a product card or a service card, switch categories with the pills, and change the quantity in the cart. A code that is not found shows a message and leaves the cart unchanged.",
            vi: "Mở POS từ Vận hành, sau đó dùng ô tìm kiếm ở đầu danh mục: ô này cũng là ô quét mã vạch, và phím F1 đưa con trỏ vào đó. Gõ tên hoặc mã để tìm, hoặc quét đúng mã sản phẩm để thêm ngay một đơn vị. Bạn cũng có thể bấm thẻ sản phẩm hoặc thẻ dịch vụ, chuyển danh mục bằng các nút tròn, và đổi số lượng trong giỏ. Mã không tìm thấy sẽ hiện thông báo và giỏ hàng không đổi.",
            es: "Abra POS desde Operaciones, luego use el campo de búsqueda en la parte superior del catálogo: también funciona como entrada del código de barras y F1 lo enfoca. Escriba un nombre o código para buscar, o escanee un código de producto exacto para agregar una unidad inmediatamente. También puede hacer clic en una tarjeta de producto o de servicio, cambiar de categoría con las píldoras y cambiar la cantidad en el carrito. Un código que no se encuentra muestra un mensaje y deja el carrito sin cambios.",
            fr: "Ouvrez POS de Operations, puis utilisez le champ de recherche en haut du catalogue : il double comme entrée de code-barres, et F1 le focalise. Tapez un nom ou un code pour rechercher, ou scanner un code de produit exact pour ajouter une unité immédiatement. Vous pouvez également cliquer sur une carte produit ou une carte service, changer les catégories avec les pilules, et changer la quantité dans le panier. Un code qui n'est pas trouvé montre un message et laisse le panier inchangé.",
            id: "Buka POS dari Operasi, kemudian gunakan bidang pencarian di bagian atas katalog: itu menggandakan sebagai masukan barcode, dan F1 memfokuskan itu. Ketik nama atau kode untuk dicari, atau scan kode produk yang tepat untuk menambahkan satu unit segera. Anda juga dapat mengklik kartu produk atau kartu layanan, mengubah kategori dengan pil, dan mengubah kuantitas pada gerobak. Sebuah kode yang tidak ditemukan menunjukkan pesan dan meninggalkan gerobak tidak berubah."
          }
        }
      ]
    },
    {
      slug: "parallel-customers",
      question: {
        en: "How do I serve several customers at the same time?",
        vi: "Làm sao phục vụ nhiều khách cùng lúc?",
        es: "¿Cómo atiendo a varios clientes al mismo tiempo?",
        fr: "Comment servir plusieurs clients en même temps ?",
        id: "Bagaimana saya melayani beberapa pelanggan pada waktu yang sama?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use New Customer above the catalog to open another cart tab. Each tab keeps its own items, customer, and quantities, so you can pause one sale, serve the next person, and switch back. The tabs live in the browser, so a refresh keeps them but a different browser or tablet does not see them. You cannot close the last open tab, and closing a tab discards its cart after confirmation.",
            vi: "Dùng New Customer phía trên danh mục để mở thêm thẻ giỏ hàng. Mỗi thẻ giữ mặt hàng, khách hàng và số lượng riêng, nên bạn có thể tạm dừng một đơn, phục vụ người tiếp theo rồi quay lại. Các thẻ nằm trong trình duyệt, nên tải lại vẫn còn nhưng trình duyệt hoặc máy tính bảng khác sẽ không thấy. Không thể đóng thẻ cuối cùng, và đóng thẻ sẽ bỏ giỏ hàng sau khi xác nhận.",
            es: "Utilice Nuevo Cliente encima del catálogo para abrir otra pestaña del carrito. Cada pestaña mantiene sus propios artículos, clientes y cantidades, por lo que puede pausar una venta, atender a la siguiente persona y volver atrás. Las pestañas se encuentran en el navegador, por lo que una actualización las mantiene pero un navegador o tableta diferente no las ve. No puede cerrar la última pestaña abierta y al cerrar una pestaña se descarta su carrito después de la confirmación.",
            fr: "Utilisez Nouveau Client au-dessus du catalogue pour ouvrir un autre onglet de panier. Chaque onglet conserve ses propres articles, clients et quantités, de sorte que vous pouvez arrêter une vente, servir la personne suivante, et revenir. Les onglets vivent dans le navigateur, donc un rafraîchissement les garde mais un navigateur ou une tablette différent ne les voit pas. Vous ne pouvez pas fermer le dernier onglet ouvert, et fermer un onglet jette son panier après confirmation.",
            id: "Gunakan Pelanggan Baru di atas katalog untuk membuka tab gerobak lain. Setiap tab menyimpan barang-barangnya sendiri, pelanggan, dan jumlah, sehingga Anda dapat menghentikan satu penjualan, melayani orang berikutnya, dan beralih kembali. Tab hidup di peramban, sehingga penyegaran membuat mereka tapi browser atau tablet yang berbeda tidak melihat mereka. Anda tidak dapat menutup tab terbuka terakhir, dan menutup tab membuang gerobaknya setelah konfirmasi."
          }
        }
      ]
    },
    {
      slug: "attach-customer",
      question: {
        en: "How do I attach a customer, and when should I use walk-in?",
        vi: "Làm sao gắn khách hàng và khi nào dùng khách tại quầy?",
        es: "¿Cómo puedo vincular a un cliente y cuándo debo utilizar el walk-in?",
        fr: "Comment puis-je joindre un client, et quand devrais-je utiliser l'accès?",
        id: "Bagaimana saya melampirkan pelanggan, dan kapan saya harus menggunakan walk-in?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use the customer card in the sale panel and search by customer ID, phone number, or name; press Enter to attach the match. If the customer is not registered, leave the sale as Walk-in — it is a valid sale and keeps the receipt clean. Clear removes the attached customer and returns the tab to Walk-in. Attaching a customer is what lets the sale appear in that customer's order history and top-customer reports.",
            vi: "Dùng thẻ khách hàng trong bảng bán và tìm theo mã khách hàng, số điện thoại hoặc tên; nhấn Enter để gắn kết quả. Nếu khách chưa đăng ký, hãy để đơn là Khách tại quầy — đơn vẫn hợp lệ và biên lai vẫn rõ ràng. Clear sẽ bỏ khách đã gắn và đưa thẻ về Khách tại quầy. Gắn khách hàng là cách để đơn xuất hiện trong lịch sử đơn của khách và báo cáo khách hàng hàng đầu.",
            es: "Utilice la tarjeta de cliente en el panel de venta y busque por ID de cliente, número de teléfono o nombre; presione Enter para adjuntar la coincidencia. Si el cliente no está registrado, deje la venta como sin cita previa: es una venta válida y mantiene el recibo limpio. Borrar elimina el cliente adjunto y devuelve la pestaña a Walk-in. Adjuntar un cliente es lo que permite que la venta aparezca en el historial de pedidos de ese cliente y en los informes de clientes principales.",
            fr: "Utilisez la carte client dans le panneau de vente et recherchez par ID client, numéro de téléphone ou nom; appuyez sur Entrée pour joindre le match. Si le client n'est pas inscrit, laissez la vente comme Walk-in — c'est une vente valide et garde le reçu propre. Effacer supprime le client attaché et retourne l'onglet à Walk-in. Joindre un client, c'est ce qui permet à la vente d'apparaître dans l'historique des commandes du client et les rapports du client supérieur.",
            id: "Gunakan kartu pelanggan di panel penjualan dan cari dengan ID pelanggan, nomor telepon, atau nama; tekan Enter untuk melampirkan kecocokan. Jika pelanggan tidak terdaftar, meninggalkan penjualan sebagai Walk-in - itu adalah penjualan yang valid dan menjaga penerimaan bersih. Hapus menghapus pelanggan yang terpasang dan kembalikan tab ke Walk-in. Mencantol pelanggan adalah apa yang memungkinkan penjualan muncul dalam sejarah pesanan pelanggan dan laporan atas pelanggan."
          }
        }
      ]
    },
    {
      slug: "stock-cap",
      question: {
        en: "Why is the quantity capped by the “in stock” number?",
        vi: "Vì sao số lượng bị giới hạn bởi số “còn hàng”?",
        es: "¿Por qué la cantidad está limitada por el número \"en stock\"?",
        fr: "Pourquoi la quantité est-elle plafonnée par le nombre de stocks ?",
        id: "Mengapa jumlah yang di tutup oleh nomor \"di stok\"?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "POS sells from one selling pile: the available quantity in the warehouse the app chooses for selling, usually the main warehouse and oldest stock first. The cart cannot exceed that available number, and the server rejects an over-stock checkout even if the browser is out of date. The number is available (on hand minus reserved), not on hand, so an unpaid order or event hold can make a product look short. The warehouse name beside the number tells you which pile it is.",
            vi: "POS bán từ một nguồn tồn: số lượng khả dụng trong kho ứng dụng chọn để bán, thường là kho chính và lô cũ nhất trước. Giỏ hàng không thể vượt số khả dụng đó, và máy chủ sẽ từ chối thanh toán vượt tồn kể cả khi trình duyệt đã cũ. Con số là khả dụng (tồn thực trừ đã giữ), không phải tồn thực, nên một đơn chưa thanh toán hoặc lượt giữ chỗ có thể làm sản phẩm trông thiếu. Tên kho cạnh con số cho biết đang lấy từ nguồn nào.",
            es: "El POS vende desde una pila de ventas: la cantidad disponible en el almacén que la aplicación elige para vender, generalmente el almacén principal y el stock más antiguo primero. El carrito no puede exceder ese número disponible y el servidor rechaza un pago por exceso de existencias incluso si el navegador no está actualizado. El número está disponible (disponible menos reservado), no disponible, por lo que un pedido impago o una retención por evento pueden hacer que un producto parezca corto. El nombre del almacén al lado del número indica de qué pila se trata.",
            fr: "POS vend à partir d'une pile de vente: la quantité disponible dans l'entrepôt l'application choisit pour la vente, généralement l'entrepôt principal et le stock le plus ancien d'abord. Le panier ne peut pas dépasser le nombre disponible, et le serveur rejette une commande surstock même si le navigateur est obsolète. Le numéro est disponible (en main moins réservé), pas en main, de sorte qu'une commande non payée ou une attente d'événement peut rendre un produit court. Le nom de l'entrepôt à côté du numéro vous indique quelle pile il est.",
            id: "POS menjual dari satu tumpukan penjualan: jumlah yang tersedia di gudang aplikasi yang memilih untuk menjual, biasanya gudang utama dan saham tertua pertama. Gerobak tidak dapat melebihi jumlah yang tersedia, dan server menolak checkout over- stok bahkan jika peramban keluar tanggal. Nomornya tersedia (di tangan dikurangi dipesan), bukan di tangan, sehingga perintah atau acara yang belum dibayar dapat membuat produk terlihat pendek. Nama gudang di samping nomor yang memberitahu Anda yang tumpukan itu."
          }
        }
      ]
    },
    {
      slug: "price-ownership",
      status: "planned",
      question: {
        en: "Who sets the price, and can a cashier override it?",
        vi: "Ai đặt giá và thu ngân có thể sửa giá không?",
        es: "¿Quién fija el precio? ¿Puede un cajero anularlo?",
        fr: "Qui fixe le prix, et un caissier peut-il le surpasser ?",
        id: "Siapa yang menetapkan harga, dan bisa kasir override itu?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The server sets the price from the product or service record; the browser sends only item IDs and quantities, so a tampered cart cannot invent a cheaper price. A cashier cannot override the price at the till today, and there is no open-item or manual-price button. If a one-off price is needed, the current workaround is to create the item in the catalog with the intended price, or handle the difference outside POS. Manager-approved overrides with an audit trail are tracked in the backlog.",
            vi: "Máy chủ đặt giá từ bản ghi sản phẩm hoặc dịch vụ; trình duyệt chỉ gửi mã mặt hàng và số lượng, nên giỏ hàng bị can thiệp không thể tạo ra giá rẻ hơn. Thu ngân hiện không thể sửa giá tại quầy, và không có nút mặt hàng mở hay nhập giá tay. Nếu cần giá một lần, cách hiện tại là tạo mặt hàng trong danh mục với giá mong muốn, hoặc xử lý phần chênh lệch ngoài POS. Việc cho quản lý duyệt sửa giá kèm nhật ký đang được ghi trong backlog.",
            es: "El servidor fija el precio a partir del registro del producto o servicio; el navegador envía sólo los ID de los artículos y las cantidades, por lo que un carrito manipulado no puede inventar un precio más barato. Un cajero no puede anular el precio en la caja registradora de hoy y no hay ningún botón para abrir artículos ni para fijar precios manualmente. Si se necesita un precio único, la solución actual es crear el artículo en el catálogo con el precio previsto o gestionar la diferencia fuera del punto de venta. Las anulaciones aprobadas por el gerente con un seguimiento de auditoría se rastrean en el trabajo pendiente.",
            fr: "Le serveur fixe le prix à partir de l'enregistrement du produit ou du service; le navigateur n'envoie que des ID d'item et des quantités, de sorte qu'un chariot falsifié ne peut inventer un prix moins cher. Un caissier ne peut pas dépasser le prix à la date d'aujourd'hui, et il n'y a pas de bouton de prix ouvert ou manuel. Si un prix unique est nécessaire, la solution actuelle est de créer l'élément dans le catalogue avec le prix prévu, ou de gérer la différence en dehors du POS. Les dépassements approuvés par le gestionnaire avec une piste de vérification sont suivis dans l'arriéré.",
            id: "Server menentukan harga dari rekaman produk atau layanan; peramban hanya mengirim ID dan jumlah butir, sehingga gerobak rusak tidak dapat menemukan harga yang lebih murah. Seorang kasir tidak dapat membatalkan harga sampai hari ini, dan tidak ada bukaan-item atau tombol manual-Price. Jika satu harga yang diperlukan, solusi saat ini adalah untuk membuat item dalam katalog dengan harga yang dimaksudkan, atau menangani perbedaan di luar POS. Manager- disetujui menimpa dengan jejak audit dilacak di backlog."
          }
        }
      ]
    },
    {
      slug: "tax-at-checkout",
      question: {
        en: "How is tax applied at checkout?",
        vi: "Thuế được áp dụng khi thanh toán như thế nào?",
        es: "¿Cómo se aplican los impuestos al finalizar la compra?",
        fr: "Comment la taxe est-elle appliquée à la caisse?",
        id: "Bagaimana pajak diterapkan di kasir?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "POS reads each item's tax code, allocates any discount across the lines, and calculates tax per line. A code can add tax on top or include it in the price. The order line and invoice keep the code, rate, treatment, taxable amount, and tax amount, and the receipt groups tax by code. When a line has no code, the company default from Tax Config applies; a zero rate hides the tax row. A later rate change cannot rewrite an open sale or a paid receipt.",
            vi: "POS đọc mã thuế của từng mục, phân bổ giảm giá theo từng dòng và tính thuế theo dòng. Mỗi mã có thể cộng thuế lên trên hoặc đã bao gồm trong giá. Dòng đơn và hóa đơn giữ mã, mức thuế, cách tính, tiền chịu thuế và tiền thuế; biên lai nhóm thuế theo mã. Khi dòng chưa có mã, mức mặc định trong Cấu hình thuế sẽ áp dụng; mức 0 sẽ ẩn dòng thuế. Đổi thuế sau này không viết lại đơn đang mở hoặc biên lai đã thanh toán.",
            es: "POS lee el código de impuestos de cada artículo, asigna cualquier descuento entre las líneas y calcula el impuesto por línea. Un código puede añadir impuestos encima o incluirlos en el precio. La línea de pedido y la factura mantienen el código, la tasa, el tratamiento, el monto imponible y el monto del impuesto, y el recibo agrupa los impuestos por código. Cuando una línea no tiene código, se aplica el valor predeterminado de la empresa de Tax Config; una tasa cero oculta la fila de impuestos. Un cambio de tarifa posterior no puede reescribir una venta abierta o un recibo pagado.",
            fr: "POS lit le code d'impôt de chaque article, alloue tout rabais sur les lignes et calcule l'impôt par ligne. Un code peut ajouter de la taxe sur le dessus ou l'inclure dans le prix. La ligne de commande et la facture conservent le code, le taux, le traitement, le montant imposable et le montant d'impôt, ainsi que les groupes de réception de l'impôt par code. Lorsqu'une ligne n'a pas de code, le défaut de l'entreprise de Tax Config s'applique; un taux zéro masque la ligne d'imposition. Un changement de taux ultérieur ne peut pas réécrire une vente ouverte ou un reçu payé.",
            id: "POS membaca kode pajak setiap item, mengalokasikan setiap diskon di seluruh baris, dan menghitung pajak per baris. Sebuah kode dapat menambahkan pajak di atas atau termasuk dalam harga. Jalur pesanan dan faktur menjaga kode, rate, pengobatan, jumlah pajak, dan jumlah pajak, dan jumlah penerimaan kelompok pajak dengan kode. Ketika sebuah baris tidak memiliki kode, perusahaan default dari Tax Config berlaku; sebuah tingkat nol menyembunyikan baris pajak. Perubahan tingkat kemudian tidak dapat menulis ulang penjualan terbuka atau tanda terima dibayar."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Tax Config", vi: "Mở Cấu hình thuế" }, path: "company_tax_config_path" }
          ]
        }
      ]
    },
    {
      slug: "apply-discount",
      question: {
        en: "How do I apply a discount code?",
        vi: "Làm sao áp dụng mã giảm giá?",
        es: "¿Cómo aplico un código de descuento?",
        fr: "Comment puis-je appliquer un code de réduction?",
        id: "Bagaimana cara menerapkan kode diskon?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Create the order first, then enter the code in the discount field and choose Apply; the field appears only after ORDER because the discount is reserved against a real order. A valid code shows its name and amount off, and the total updates before payment. Remove releases the code, as do void and an abandoned QR payment. The code is consumed only when the invoice is paid, and the receipt shows the discount line when it is greater than zero.",
            vi: "Tạo đơn trước, sau đó nhập mã vào ô giảm giá và chọn Apply; ô này chỉ hiện sau khi bấm ORDER vì mã được giữ trên một đơn thật. Mã hợp lệ hiện tên và số tiền giảm, tổng cập nhật trước khi thanh toán. Remove sẽ giải phóng mã, tương tự khi hủy đơn hoặc bỏ dở thanh toán QR. Mã chỉ bị dùng khi hóa đơn được thanh toán, và biên lai hiện dòng giảm giá khi số tiền lớn hơn 0.",
            es: "Primero cree el pedido, luego ingrese el código en el campo de descuento y elija Aplicar; el campo aparece solo después del PEDIDO porque el descuento está reservado para un pedido real. Un código válido muestra su nombre y monto de descuento, y el total se actualiza antes del pago. Eliminar libera el código, al igual que anular y abandonar un pago QR. El código se consume sólo cuando se paga la factura y el recibo muestra la línea de descuento cuando es mayor que cero.",
            fr: "Créez l'ordre d'abord, puis entrez le code dans le champ de réduction et choisissez Appliquer ; le champ n'apparaît qu'après COMMANDE parce que la réduction est réservée contre une commande réelle. Un code valide indique son nom et son montant ainsi que le total des mises à jour avant paiement. Supprimer libère le code, tout comme le vide et un paiement QR abandonné. Le code n'est consommé que lorsque la facture est payée, et le reçu indique la ligne de rabais lorsqu'elle est supérieure à zéro.",
            id: "Buat urutan pertama, kemudian masukkan kode di daerah diskon dan pilih Terapkan; ruas muncul hanya setelah ORDER karena diskon disediakan terhadap urutan nyata. Kode yang valid menunjukkan nama dan jumlahnya mati, dan pemutakhiran total sebelum pembayaran. Hapus kode, seperti melakukan kekosongan dan pembayaran QR ditinggalkan. Kode ini dikonsumsi hanya ketika faktur dibayar, dan penerimaan menunjukkan baris diskon ketika lebih besar dari nol."
          }
        }
      ]
    },
    {
      slug: "cash-and-qr",
      question: {
        en: "How do cash payments, change, and QR payments work?",
        vi: "Thanh toán tiền mặt, tiền thừa và QR hoạt động thế nào?",
        es: "¿Cómo funcionan los pagos en efectivo, cambio y pagos QR?",
        fr: "Comment fonctionnent les paiements en espèces, les changements et les paiements en espèces?",
        id: "Bagaimana pembayaran tunai, perubahan, dan pembayaran QR bekerja?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The payment buttons come from the payment methods appointed to the branch. For cash, enter the amount received or use a quick-cash button; POS computes the change live before you confirm. For QR, POS shows the code and waits for the gateway confirmation; Cancel while waiting voids the pending transaction and releases the order. A paid sale shows Print Receipt and New Sale, and the payment is recorded against the invoice, not against the cart.",
            vi: "Các nút thanh toán lấy từ phương thức thanh toán được gán cho chi nhánh. Với tiền mặt, nhập số tiền nhận hoặc dùng nút tiền nhanh; POS tính tiền thừa ngay trước khi xác nhận. Với QR, POS hiện mã và chờ cổng thanh toán xác nhận; nút Cancel khi đang chờ sẽ hủy giao dịch đang chờ và giải phóng đơn. Đơn đã thanh toán hiện Print Receipt và New Sale, và khoản thanh toán được ghi vào hóa đơn, không phải vào giỏ hàng.",
            es: "Los botones de pago provienen de los medios de pago asignados a la sucursal. Para efectivo, ingrese el monto recibido o use un botón de pago rápido; POS calcula el cambio en vivo antes de confirmarlo. Para QR, el POS muestra el código y espera la confirmación de la puerta de enlace; Cancelar mientras se espera anula la transacción pendiente y libera la orden. Una venta pagada muestra Imprimir recibo y Nueva venta, y el pago se registra en la factura, no en el carrito.",
            fr: "Les boutons de paiement proviennent des méthodes de paiement assignées à la succursale. Pour l'argent comptant, inscrivez le montant reçu ou utilisez un bouton en espèces; POS calcule le changement en direct avant de confirmer. Pour QR, POS affiche le code et attend la confirmation de la passerelle; Annuler en attendant vide la transaction en attente et relâche la commande. Une vente payée montre Print Receipt et New Sale, et le paiement est enregistré sur la facture, pas sur le panier.",
            id: "Tombol pembayaran berasal dari metode pembayaran yang ditunjuk ke cabang. Untuk uang tunai, masukkan jumlah yang diterima atau gunakan tombol cepat-cash; POS menghitung perubahan hidup sebelum Anda mengkonfirmasi. Untuk QR, POS menampilkan kode dan menunggu konfirmasi gerbang; Batal ketika menunggu void transaksi tertunda dan melepaskan perintah. Sebuah penjualan dibayar menunjukkan Cetak Menerima dan Sale Baru, dan pembayaran dicatat terhadap faktur, bukan terhadap gerobak."
          }
        }
      ]
    },
    {
      slug: "void-before-payment",
      question: {
        en: "How do I void a sale before payment, and what is released?",
        vi: "Làm sao hủy đơn trước khi thanh toán và những gì được giải phóng?",
        es: "¿Cómo anulo una venta antes del pago y qué se libera?",
        fr: "Comment annuler une vente avant le paiement, et ce qui est libéré?",
        id: "Bagaimana saya membatalkan penjualan sebelum pembayaran, dan apa yang dirilis?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "After ORDER, use Cancel on the sale panel and confirm the void. The app cancels the order in the database, releases its stock reservation, and releases any discount code reserved on it. The tab returns to an editable state or a new sale, depending on where you were. This is a pre-payment void only; a paid sale must go through the refund process, where money and stock reversal are handled separately.",
            vi: "Sau khi bấm ORDER, dùng Cancel trên bảng bán và xác nhận hủy. Ứng dụng hủy đơn trong cơ sở dữ liệu, giải phóng lượng tồn đã giữ và trả lại mã giảm giá đã giữ trên đơn. Thẻ quay về trạng thái sửa được hoặc đơn mới, tùy vị trí. Đây chỉ là hủy trước thanh toán; đơn đã thanh toán phải đi theo quy trình hoàn tiền, nơi việc hoàn tiền và hoàn tồn được xử lý riêng.",
            es: "Después del PEDIDO, use Cancelar en el panel de venta y confirme la anulación. La aplicación cancela el pedido en la base de datos, libera su reserva de stock y libera cualquier código de descuento reservado en él. La pestaña vuelve a un estado editable o una nueva venta, dependiendo de dónde estabas. Esta es una anulación de pago anticipado únicamente; una venta pagada debe pasar por el proceso de reembolso, donde el dinero y la reversión de acciones se manejan por separado.",
            fr: "Après COMMANDE, utiliser Annuler sur le panneau de vente et confirmer le vide. L'application annule la commande dans la base de données, libère sa réservation de stock, et libère tout code de réduction réservé sur elle. L'onglet retourne à un état modifiable ou à une nouvelle vente, selon où vous étiez. Il s'agit d'un défaut de paiement préalable seulement; une vente payée doit passer par le processus de remboursement, où l'argent et l'inversion des stocks sont traités séparément.",
            id: "Setelah ORDER, gunakan Batal pada panel penjualan dan mengkonfirmasi kekosongan. Aplikasi ini membatalkan urutan dalam basis data, merilis pemesanan sahamnya, dan melepaskan setiap kode diskon yang disediakan di atasnya. Tab kembali ke negara yang dapat disunting atau penjualan baru, tergantung di mana Anda berada. Ini adalah pembayaran pra-pembayaran saja; penjualan dibayar harus melalui proses pengembalian uang, di mana uang dan pembalikan saham ditangani secara terpisah."
          }
        }
      ]
    },
    {
      slug: "receipt-printing",
      question: {
        en: "How do I print a receipt, and what does it contain?",
        vi: "Làm sao in biên lai và biên lai gồm những gì?",
        es: "¿Cómo imprimo un recibo y qué contiene?",
        fr: "Comment puis-je imprimer un reçu et que contient-il?",
        id: "Bagaimana cara mencetak tanda terima, dan apa isinya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "After payment, choose Print Receipt; the app opens the browser print dialog with an 80 mm slip layout containing the branch, time, cashier, lines, subtotal, discount, tax, total, tender, and change. Only the slip is printed, not the whole application. This uses the browser and the operating system's printer, so a thermal receipt printer needs its own driver. There is no direct thermal-printer integration yet.",
            vi: "Sau khi thanh toán, chọn Print Receipt; ứng dụng mở hộp thoại in của trình duyệt với bố cục phiếu 80 mm gồm chi nhánh, thời gian, thu ngân, các dòng hàng, tạm tính, giảm giá, thuế, tổng, tiền nhận và tiền thừa. Chỉ phiếu được in, không in toàn bộ ứng dụng. Cách này dùng trình duyệt và máy in của hệ điều hành, nên máy in nhiệt cần driver riêng. Hiện chưa có tích hợp trực tiếp với máy in nhiệt.",
            es: "Después del pago, elija Imprimir recibo; la aplicación abre el cuadro de diálogo de impresión del navegador con un diseño de comprobante de 80 mm que contiene la sucursal, la hora, el cajero, las líneas, el subtotal, el descuento, los impuestos, el total, la oferta y el cambio. Sólo se imprime el comprobante, no toda la solicitud. Esto utiliza el navegador y la impresora del sistema operativo, por lo que una impresora térmica de recibos necesita su propio controlador. Aún no existe una integración directa con la impresora térmica.",
            fr: "Après paiement, choisissez Print Receipt; l'application ouvre la boîte de dialogue d'impression du navigateur avec une mise en page de 80 mm contenant la branche, le temps, le caissier, les lignes, le sous-total, l'escompte, la taxe, le total, l'offre et le changement. Seul le feuillet est imprimé, et non la demande complète. Cela utilise le navigateur et l'imprimante du système d'exploitation, donc une imprimante de réception thermique a besoin de son propre pilote. Il n'y a pas encore d'intégration directe des empreintes thermiques.",
            id: "Setelah pembayaran, pilih Penerimaan Cetak; aplikasi membuka dialog cetak peramban dengan tata letak slip 80 mm yang berisi cabang, waktu, kasir, baris, subtotal, diskon, pajak, total, tender, dan perubahan. Hanya slip dicetak, bukan seluruh aplikasi. Ini menggunakan peramban dan pencetak sistem operasi, sehingga sebuah pencetak penerimaan termal membutuhkan pengemudinya sendiri. Belum ada integrasi thermal- pencetak langsung."
          }
        }
      ]
    },
    {
      slug: "lock-terminal",
      question: {
        en: "How do I lock and unlock the terminal?",
        vi: "Làm sao khóa và mở khóa quầy?",
        es: "¿Cómo bloqueo y desbloqueo el terminal?",
        fr: "Comment verrouiller et déverrouiller le terminal ?",
        id: "Bagaimana cara mengunci dan membuka terminal?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use Lock Terminal in the POS header. The lock is enforced by the server, not just by the screen, so checkout and payment return a locked response until someone unlocks it with a valid password. The cart stays behind the overlay, so a short break does not lose the sale. Unlocking requires the signed-in user's password and is recorded as a terminal action.",
            vi: "Dùng Lock Terminal ở đầu màn hình POS. Khóa được máy chủ thực thi, không chỉ trên màn hình, nên thao tác tạo đơn và thanh toán trả về trạng thái khóa cho đến khi có người mở bằng mật khẩu hợp lệ. Giỏ hàng vẫn nằm sau lớp phủ, nên nghỉ ngắn không làm mất đơn. Mở khóa cần mật khẩu của người đang đăng nhập và được ghi nhận là thao tác trên quầy.",
            es: "Utilice Lock Terminal en el encabezado del POS. El bloqueo lo aplica el servidor, no solo la pantalla, por lo que el pago y el pago devuelven una respuesta bloqueada hasta que alguien lo desbloquea con una contraseña válida. El carrito se queda detrás de la superposición, por lo que un breve descanso no hace perder la venta. El desbloqueo requiere la contraseña del usuario que inició sesión y se registra como una acción del terminal.",
            fr: "Utilisez Lock Terminal dans l'en-tête POS. Le verrouillage est imposé par le serveur, pas seulement par l'écran, donc la commande et le paiement retournent une réponse verrouillée jusqu'à ce que quelqu'un la déverrouille avec un mot de passe valide. Le chariot reste derrière la superposition, donc une courte pause ne perd pas la vente. Déverrouillage nécessite le mot de passe de l'utilisateur connecté et est enregistré comme une action de terminal.",
            id: "Gunakan Terminal Kunci dalam header POS. Kunci dipaksa oleh server, tidak hanya oleh layar, jadi cek dan pembayaran mengembalikan respon terkunci sampai seseorang membukanya dengan kata sandi yang valid. Gerobak tetap di belakang overlay, sehingga istirahat singkat tidak kehilangan penjualan. Buka kunci memerlukan tanda-dalam sandi pengguna dan direkam sebagai aksi terminal."
          }
        }
      ]
    },
    {
      slug: "pos-limits",
      status: "planned",
      question: {
        en: "What can’t I do in POS today?",
        vi: "Hiện tại POS chưa làm được những gì?",
        es: "¿Qué no puedo hacer hoy en TPV?",
        fr: "Que puis-je faire en POS aujourd'hui ?",
        id: "Apa yang tidak bisa saya lakukan di POS hari ini?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "POS is a checkout surface, not a full till manager. It does not refund or exchange a paid sale, open a cash drawer, count a float, close a cash shift, override a price, sell an open item, split one payment across methods, work offline, or drive a thermal printer directly. Paid refunds belong to the Refunds workflow, and cash/shift closing belongs to Store Manager. These are deliberate current limits, not hidden buttons, and each is tracked in the backlog.",
            vi: "POS là bề mặt thanh toán, không phải công cụ quản lý quầy đầy đủ. POS không hoàn tiền hay đổi hàng đã thanh toán, không mở ngăn kéo tiền, không đếm tiền đầu ca, không đóng ca tiền mặt, không sửa giá, không bán mặt hàng mở, không tách một khoản thanh toán qua nhiều phương thức, không hoạt động ngoại tuyến và không điều khiển trực tiếp máy in nhiệt. Hoàn tiền đã thanh toán thuộc quy trình Hoàn tiền, còn đóng ca/tiền mặt thuộc Store Manager. Đây là các giới hạn có chủ đích, không phải nút bị ẩn, và mỗi mục đều có trong backlog.",
            es: "El POS es una superficie de pago, no un administrador de caja llena. No reembolsa ni cambia una venta pagada, no abre una caja registradora, no cuenta un flotador, no cierra un turno de efectivo, no anula un precio, no vende un artículo abierto, no divide un pago entre métodos, no trabaja sin conexión ni maneja una impresora térmica directamente. Los reembolsos pagados pertenecen al flujo de trabajo de Reembolsos y el cierre de efectivo/turno pertenece al Gerente de tienda. Estos son límites actuales deliberados, no botones ocultos, y cada uno de ellos se rastrea en el trabajo pendiente.",
            fr: "POS est une surface de caisse, pas un gestionnaire complet. Il ne rembourse ni n'échange une vente payée, ouvre un tiroir à espèces, compte un flotteur, ferme un poste de caisse, remplace un prix, vend un article ouvert, divise un paiement entre les méthodes, travaille hors ligne, ou conduit une imprimante thermique directement. Les remboursements payés appartiennent au flux de travail Remboursements, et la clôture de l'encaisse/du poste appartient à Store Manager. Ce sont des limites actuelles délibérées, pas des boutons cachés, et chacun est suivi dans l'arriéré.",
            id: "POS adalah permukaan kasir, tidak penuh sampai manajer. Ini tidak mengembalikan atau pertukaran penjualan dibayar, membuka laci tunai, menghitung float, menutup pergeseran uang tunai, menimpa harga, menjual item terbuka, membagi satu pembayaran melintasi metode, bekerja offline, atau drive pencetak termal secara langsung. Pengembalian uang adalah hasil kerja Refunt, dan penutupan uang tunai / shift milik Manajer Toko. Ini adalah batas yang disengaja saat ini, bukan tombol tersembunyi, dan masing-masing dilacak dalam backlog."
          }
        }
      ]
    }
  ]
}
