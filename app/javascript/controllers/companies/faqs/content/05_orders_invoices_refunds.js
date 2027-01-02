export default {
  key: "orders_invoices_refunds",
  icon: "receipt_long",
  title: {
    en: "Orders, invoices & refunds",
    es: "Pedidos, facturas y reembolsos",
    fr: "Commandes, factures et remboursements",
    id: "Perintah, faktur & pengembalian dana",
    vi: "Đơn hàng, hóa đơn & hoàn tiền"
  },
  questions: [
    {
      slug: "order-invoice-transaction",
      question: {
        en: "What is the difference between an order, an invoice, and a transaction?",
        es: "¿Cuál es la diferencia entre un pedido, una factura y una transacción?",
        fr: "Quelle est la différence entre une commande, une facture et une transaction?",
        id: "Apa perbedaan antara perintah, faktur, dan transaksi?",
        vi: "Sự khác nhau giữa đơn hàng, hóa đơn và giao dịch là gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "An order is the commercial header: who bought what, with line items and price snapshots; its total is derived from those lines. An invoice is the money document for that order, with a payment status of unpaid, paid, or voided. A transaction is one payment attempt or receipt against the invoice, with its own method, amount, and gateway reference. In short: the order says what was sold, the invoice says how much is owed, and transactions say what was actually paid.",
            es: "Un pedido es el encabezado comercial: quién compró qué, con líneas de pedido e instantáneas de precios; su total se deriva de esas líneas. Una factura es el documento monetario de ese pedido, con un estado de pago de impago, pagado o anulado. Una transacción es un intento de pago o recibo contra la factura, con su propio método, monto y referencia de pasarela. En resumen: la orden dice lo que se vendió, la factura dice cuánto se debe y las transacciones dicen lo que realmente se pagó.",
            fr: "Une commande est l'en-tête commercial: qui a acheté quoi, avec des articles de ligne et des instantanés de prix; son total est dérivé de ces lignes. Une facture est le document d'argent pour cette commande, avec un statut de paiement impayé, payé, ou annulé. Une transaction est une tentative de paiement ou un reçu par rapport à la facture, avec sa propre méthode, son montant et sa référence de passerelle. Bref : la commande dit ce qui a été vendu, la facture indique le montant dû, et les transactions disent ce qui a été réellement payé.",
            id: "Perintah adalah header komersial: siapa membeli apa, dengan item baris dan snapshot harga; totalnya berasal dari baris tersebut. Sebuah faktur adalah dokumen uang untuk urutan itu, dengan status pembayaran yang belum dibayar, dibayar, atau dibatalkan. Transaksi adalah salah satu upaya pembayaran atau tanda terima terhadap faktur, dengan metode sendiri, jumlah, dan referensi gerbang. Singkatnya: perintah mengatakan apa yang dijual, faktur mengatakan berapa banyak hutang, dan transaksi mengatakan apa yang sebenarnya dibayar.",
            vi: "Đơn hàng là phần đầu thương mại: ai mua gì, với các dòng hàng và giá đã sao lưu; tổng tiền được tính từ các dòng đó. Hóa đơn là chứng từ tiền của đơn, có trạng thái chưa thanh toán, đã thanh toán hoặc đã hủy. Giao dịch là một lần thanh toán hoặc biên nhận trên hóa đơn, có phương thức, số tiền và mã tham chiếu cổng thanh toán riêng. Tóm lại: đơn hàng nói bán gì, hóa đơn nói còn nợ bao nhiêu, giao dịch nói đã trả thực tế bao nhiêu."
          }
        }
      ]
    },
    {
      slug: "order-statuses",
      question: {
        en: "What do order, payment, and fulfilment statuses mean?",
        es: "¿Qué significan los estados de pedido, pago y cumplimiento?",
        fr: "Que signifient les états d'ordre, de paiement et d'exécution?",
        id: "Apa yang memesan, pembayaran, dan status pemenuhan berarti?",
        vi: "Trạng thái đơn hàng, thanh toán và bàn giao có ý nghĩa gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "They are three separate axes, so do not read one as the other. The order workflow follows the commercial lifecycle (draft, pending, confirmed, in progress, completed, cancelled, and so on). Payment lives on the invoice: unpaid, paid, or voided, derived from completed transactions. Fulfilment is about handing goods over: unfulfilled, ready, or handed over, with a channel such as walk-in, click and collect, local delivery, or phone hold. An order can be paid but not handed over, which is exactly what the Store Manager queue highlights.",
            es: "Son tres ejes separados, por lo que no leas uno como el otro. El flujo de trabajo del pedido sigue el ciclo de vida comercial (borrador, pendiente, confirmado, en curso, completado, cancelado, etc.). El pago permanece en la factura: impago, pagado o anulado, derivado de transacciones completadas. El cumplimiento consiste en entregar mercancías: no cumplimentadas, listas o entregadas, con un canal como sin cita previa, hacer clic y recoger, entrega local o retención telefónica. Un pedido se puede pagar pero no entregar, que es exactamente lo que resalta la cola del Administrador de tienda.",
            fr: "Ce sont trois axes distincts, donc ne lisez pas l'un comme l'autre. Le déroulement de la commande suit le cycle de vie commercial (ébauche, en attente, confirmée, en cours, achevée, annulée, etc.). Le paiement demeure sur la facture : impayé, payé ou annulé, tiré d'opérations terminées. L'exécution consiste à remettre des marchandises : non remplies, prêtes ou remises, avec un canal tel que le passage, le clic et la collecte, la livraison locale ou la prise de téléphone. Une commande peut être payée mais non remise, ce qui est exactement ce que souligne la file d'attente de Store Manager.",
            id: "Mereka adalah tiga sumbu terpisah, jadi tidak membaca satu sama lain. Orde arus kerja mengikuti lifecycle komersial (draft, tertunda, dikonfirmasi, dalam proses, selesai, dibatalkan, dan seterusnya). Pembayaran hidup pada faktur: belum dibayar, dibayar, atau dibatalkan, berasal dari transaksi selesai. Kepuasan adalah tentang menyerahkan barang: belum terpenuhi, siap, atau menyerahkan, dengan saluran seperti walk- in, klik dan kumpulkan, pengiriman lokal, atau terus telepon. Sebuah perintah dapat dibayar tetapi tidak diserahkan, yang persis apa Manajer Toko antrian highlights.",
            vi: "Đây là ba trục riêng, nên đừng đọc trạng thái này như trạng thái kia. Quy trình đơn hàng theo vòng đời thương mại (nháp, chờ, xác nhận, đang xử lý, hoàn tất, hủy, v.v.). Thanh toán nằm trên hóa đơn: chưa thanh toán, đã thanh toán hoặc đã hủy, được suy ra từ các giao dịch hoàn tất. Bàn giao nói về việc trao hàng: chưa giao, sẵn sàng hoặc đã bàn giao, với kênh như tại quầy, đặt và nhận, giao hàng hoặc giữ qua điện thoại. Một đơn có thể đã thanh toán nhưng chưa bàn giao, và đó chính là điều hàng đợi Store Manager làm nổi bật."
          }
        }
      ]
    },
    {
      slug: "find-a-sale",
      question: {
        en: "Where do I find a sale after checkout?",
        es: "¿Dónde encuentro una oferta después del pago?",
        fr: "Où trouver une vente après la caisse ?",
        id: "Di mana saya menemukan penjualan setelah checkout?",
        vi: "Tìm một đơn đã bán ở đâu sau khi thanh toán?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Orders from the Sales sidebar group. The list supports text search and filters, and a row opens the order detail with its lines, customer, invoice, and receipt action. Invoices has its own list if you need to find the money document directly. From POS, the Orders link in the header opens the same list, so a cashier can hand a past sale to a manager without leaving the till.",
            es: "Abra Órdenes desde el grupo de la barra lateral Ventas. La lista admite filtros y búsqueda de texto, y una fila abre el detalle del pedido con sus líneas, cliente, factura y acción de recibo. Facturas tiene su propia lista si necesita encontrar el documento de dinero directamente. Desde POS, el enlace Pedidos en el encabezado abre la misma lista, por lo que un cajero puede entregar una venta anterior a un gerente sin salir de la caja.",
            fr: "Commandes ouvertes du groupe de ventes. La liste prend en charge la recherche de texte et les filtres, et une ligne ouvre le détail de la commande avec ses lignes, client, facture, et l'action de réception. Les factures ont leur propre liste si vous avez besoin de trouver le document d'argent directement. Depuis POS, le lien Commandes dans l'en-tête ouvre la même liste, de sorte qu'un caissier peut remettre une vente passée à un gestionnaire sans quitter la till.",
            id: "Buka Order dari kelompok samping Sales. Daftar mendukung pencarian teks dan penyaring, dan baris membuka detail urutan dengan baris, pelanggan, faktur, dan aksi penerimaan. Invoices memiliki daftar sendiri jika Anda perlu menemukan dokumen uang secara langsung. Dari POS, Tautan Perintah dalam header membuka daftar yang sama, sehingga kasir dapat menyerahkan penjualan masa lalu ke manajer tanpa meninggalkan sampai.",
            vi: "Mở Đơn hàng trong nhóm Bán hàng ở thanh bên. Danh sách hỗ trợ tìm kiếm và bộ lọc; bấm một dòng để mở chi tiết đơn với các dòng hàng, khách hàng, hóa đơn và thao tác in biên lai. Hóa đơn có danh sách riêng nếu cần tìm chứng từ tiền trực tiếp. Từ POS, liên kết Orders ở đầu trang mở cùng danh sách đó, nên thu ngân có thể chuyển một đơn cũ cho quản lý mà không rời quầy."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Orders", vi: "Mở Đơn hàng" }, path: "company_orders_path" },
            { label: { en: "Open Invoices", vi: "Mở Hóa đơn" }, path: "company_invoices_path" }
          ]
        }
      ]
    },
    {
      slug: "when-invoice-is-paid",
      question: {
        en: "When does an invoice become paid?",
        es: "¿Cuándo se paga una factura?",
        fr: "Quand une facture est-elle payée?",
        id: "Kapan faktur dibayar?",
        vi: "Khi nào hóa đơn chuyển sang đã thanh toán?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "An invoice becomes paid when the sum of its completed transactions reaches or exceeds the invoice total. A pending QR transaction does not count until the gateway confirms it, and a failed or cancelled transaction never counts. The status is derived from the transactions rather than typed by a person, so it cannot drift from the money records. A voided invoice is a separate state from unpaid.",
            es: "Una factura se paga cuando la suma de sus transacciones completadas alcanza o excede el total de la factura. Una transacción QR pendiente no cuenta hasta que la puerta de enlace la confirma, y ​​una transacción fallida o cancelada nunca cuenta. El estado se deriva de las transacciones en lugar de ser escrito por una persona, por lo que no puede derivarse de los registros monetarios. Una factura anulada es un estado separado de la impaga.",
            fr: "Une facture est payée lorsque la somme de ses transactions terminées atteint ou dépasse le total de la facture. Une transaction QR en attente ne compte pas tant que la passerelle ne la confirme pas, et une transaction échouée ou annulée ne compte jamais. Le statut est dérivé des transactions plutôt que dactylographié par une personne, de sorte qu'il ne peut pas dériver des documents monétaires. Une facture annulée est un état distinct du non-paiement.",
            id: "Sebuah faktur akan dibayar ketika jumlah transaksi selesai mencapai atau melebihi total faktur. Transaksi QR yang tertunda tidak dihitung sampai pintu gerbang mengonfirmasinya, dan transaksi yang gagal atau dibatalkan tidak pernah dihitung. Status ini berasal dari transaksi daripada diketik oleh seseorang, sehingga tidak dapat hanyut dari catatan uang. Sebuah faktur voided adalah negara terpisah dari yang belum dibayar.",
            vi: "Hóa đơn chuyển sang đã thanh toán khi tổng các giao dịch hoàn tất đạt hoặc vượt tổng tiền hóa đơn. Giao dịch QR đang chờ không được tính cho đến khi cổng thanh toán xác nhận, và giao dịch thất bại hoặc đã hủy không bao giờ được tính. Trạng thái được suy ra từ giao dịch chứ không do người nhập, nên không thể lệch với sổ tiền. Hóa đơn đã hủy là trạng thái riêng, không phải chưa thanh toán."
          }
        }
      ]
    },
    {
      slug: "pay-outside-pos",
      status: "planned",
      question: {
        en: "Can I take payment outside POS?",
        es: "¿Puedo recibir pagos fuera del POS?",
        fr: "Puis-je prendre le paiement en dehors du POS?",
        id: "Dapatkah saya mengambil pembayaran di luar POS?",
        vi: "Có thể thu tiền ngoài POS không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Not through a guided payment screen today. POS is the only place where the app creates the invoice, transactions, stock movement, discount consumption, and receipt in one flow. The Orders and Invoices pages let you review and correct records, but they do not offer a “take payment” button. If money was collected outside the system, record it through the supported payment flow or ask an administrator before editing transaction rows directly. A dedicated payment screen for non-POS orders is tracked in the backlog.",
            es: "Hoy no a través de una pantalla de pago guiado. POS es el único lugar donde la aplicación crea la factura, las transacciones, el movimiento de existencias, el consumo de descuento y el recibo en un solo flujo. Las páginas de Pedidos y Facturas le permiten revisar y corregir registros, pero no ofrecen un botón para \"recibir pago\". Si el dinero se cobró fuera del sistema, regístrelo a través del flujo de pago admitido o consulte a un administrador antes de editar las filas de transacciones directamente. En el trabajo pendiente se realiza un seguimiento de una pantalla de pago dedicada para pedidos que no son POS.",
            fr: "Pas par un écran de paiement. POS est le seul endroit où l'application crée la facture, les transactions, le mouvement des stocks, la consommation de rabais et la réception en un seul flux. Les pages Commandes et Factures vous permettent d'examiner et de corriger les enregistrements, mais ils n'offrent pas un bouton de paiement de prise. Si de l'argent a été collecté en dehors du système, enregistrez-le via le flux de paiement supporté ou demandez à un administrateur avant d'éditer directement les lignes de transaction. Un écran de paiement dédié pour les commandes non-POS est suivi dans l'arriéré.",
            id: "Tidak melalui layar pembayaran yang dipandu hari ini. POS adalah satu-satunya tempat di mana aplikasi menciptakan faktur, transaksi, pergerakan saham, konsumsi diskon, dan penerimaan dalam satu aliran. Perintah dan halaman Invoices membiarkan Anda meninjau dan benar catatan, tetapi mereka tidak menawarkan tombol \"mengambil pembayaran\". Jika uang dikumpulkan di luar sistem, rekam melalui aliran pembayaran yang didukung atau tanyakan administrator sebelum menyunting transaksi baris secara langsung. Sebuah layar pembayaran khusus untuk perintah non- POS dilacak di backlog.",
            vi: "Hiện chưa có màn hình thu tiền có hướng dẫn ngoài POS. POS là nơi duy nhất ứng dụng tạo hóa đơn, giao dịch, biến động tồn, sử dụng giảm giá và biên lai trong một luồng. Trang Đơn hàng và Hóa đơn cho phép xem và sửa bản ghi, nhưng không có nút “thu tiền”. Nếu tiền đã được thu ngoài hệ thống, hãy ghi nhận qua luồng thanh toán được hỗ trợ hoặc hỏi quản trị viên trước khi sửa trực tiếp các dòng giao dịch. Màn hình thanh toán riêng cho đơn ngoài POS đang được ghi trong backlog."
          }
        }
      ]
    },
    {
      slug: "how-refunds-work",
      question: {
        en: "How do refunds work in the app?",
        es: "¿Cómo funcionan los reembolsos en la aplicación?",
        fr: "Comment fonctionnent les remboursements dans l'application?",
        id: "Bagaimana proses pengembalian dana dalam aplikasi?",
        vi: "Hoàn tiền trong ứng dụng hoạt động thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A refund is a request record that follows your company's own refund workflow, bound to a refund category. You link it to the customer, order, invoice, transaction, product, or payment method it concerns, then move it through Submit, Review, and Approve (the default steps). The approval records who decided and when, and the refund list keeps the history. The actual money and stock reversal is a separate manual step outside the request, so approval does not move cash by itself.",
            es: "Un reembolso es un registro de solicitud que sigue el flujo de trabajo de reembolso propio de su empresa, vinculado a una categoría de reembolso. Lo vincula al cliente, pedido, factura, transacción, producto o método de pago correspondiente y luego lo mueve a través de Enviar, Revisar y Aprobar (los pasos predeterminados). La aprobación registra quién decidió y cuándo, y la lista de reembolsos mantiene el historial. La reversión real de dinero y acciones es un paso manual separado fuera de la solicitud, por lo que la aprobación no mueve efectivo por sí sola.",
            fr: "Un remboursement est un dossier de demande qui suit le processus de remboursement de votre entreprise, lié à une catégorie de remboursement. Vous le liez au client, à la commande, à la facture, à la transaction, au produit ou au mode de paiement qu'il concerne, puis le déplacez par Soumettre, examiner et approuver (les étapes par défaut). Les dossiers d'approbation qui ont été déterminés et quand, et la liste de remboursement conserve l'historique. L'argent réel et l'inversion des stocks constituent une étape manuelle distincte en dehors de la demande, de sorte que l'approbation ne déplace pas l'argent comptant par elle-même.",
            id: "Sebuah pengembalian dana adalah sebuah permintaan yang mengikuti alur kerja pengembalian dana perusahaan Anda sendiri, terikat ke kategori pengembalian dana. Anda menghubungkannya dengan pelanggan, ketertiban, faktur, transaksi, produk, atau metode pembayaran yang bersangkutan, kemudian memindahkannya melalui Submit, Review, dan Approve (langkah baku). Catatan persetujuan yang memutuskan dan kapan, dan daftar pengembalian dana menyimpan sejarah. Uang yang sebenarnya dan pembalikan saham adalah langkah manual yang terpisah di luar permintaan, jadi persetujuan tidak memindahkan uang tunai dengan sendirinya.",
            vi: "Hoàn tiền là bản ghi yêu cầu theo quy trình hoàn tiền của công ty bạn, gắn với một danh mục hoàn tiền. Bạn liên kết yêu cầu với khách hàng, đơn hàng, hóa đơn, giao dịch, sản phẩm hoặc phương thức thanh toán liên quan, rồi chuyển qua các bước Gửi, Xem xét và Duyệt (các bước được tạo sẵn). Việc duyệt ghi lại ai quyết định và khi nào, danh sách hoàn tiền giữ lịch sử. Việc hoàn tiền và hoàn tồn thực tế là bước thủ công riêng bên ngoài yêu cầu, nên duyệt không tự động chuyển tiền."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Refunds", vi: "Mở Hoàn tiền" }, path: "company_refunds_path" }
          ]
        }
      ]
    },
    {
      slug: "refund-no-auto-reversal",
      status: "manual",
      question: {
        en: "Why doesn’t a refund reverse money or stock automatically?",
        es: "¿Por qué un reembolso no revierte el dinero o las acciones automáticamente?",
        fr: "Pourquoi un remboursement ne reverse-t-il pas automatiquement l'argent ou les actions ?",
        id: "Mengapa tidak mengembalikan uang terbalik atau saham secara otomatis?",
        vi: "Vì sao hoàn tiền không tự động hoàn tiền hoặc hoàn tồn?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The app treats the refund request and the money/stock reversal as different responsibilities. The request captures the reason, approval, and links to the original sale, while the actual reversal depends on how the money was collected and whether the goods can be resold. Automating it would require a gateway refund, a stock receipt, and a re-pricing decision in one transaction. Today the approval is recorded in the app and a person completes the reversal; automatic reversal is tracked in the backlog.",
            es: "La aplicación trata la solicitud de reembolso y la reversión de dinero/acciones como responsabilidades diferentes. La solicitud captura el motivo, la aprobación y los enlaces a la venta original, mientras que la reversión real depende de cómo se cobró el dinero y si los bienes se pueden revender. Automatizarlo requeriría un reembolso de puerta de enlace, un recibo de existencias y una decisión de cambio de precio en una sola transacción. Hoy la aprobación queda registrada en la app y una persona completa la reversión; La reversión automática se rastrea en el trabajo pendiente.",
            fr: "L'application traite la demande de remboursement et l'inversion d'argent/stock comme des responsabilités différentes. La demande tient compte de la raison, de l'approbation et des liens avec la vente initiale, alors que l'inverse dépend de la façon dont l'argent a été recueilli et de la possibilité de revendre les marchandises. Pour l'automatiser, il faudrait un remboursement de passerelle, un reçu d'actions et une décision de réévaluation dans une transaction. Aujourd'hui, l'approbation est enregistrée dans l'application et une personne complète l'inversion; l'inversion automatique est suivie dans l'arriéré.",
            id: "Aplikasi ini memperlakukan permintaan pengembalian dana dan pembalikan uang / saham sebagai tanggung jawab yang berbeda. Permintaan menangkap alasan, persetujuan, dan link ke penjualan asli, sedangkan pembalikan sebenarnya tergantung pada bagaimana uang dikumpulkan dan apakah barang dapat dijual kembali. Otomatis itu akan membutuhkan gateway pengembalian, penerimaan saham, dan keputusan harga kembali dalam satu transaksi. Hari ini persetujuan direkam dalam aplikasi dan seseorang melengkapi pembalikan; pembalikan otomatis dilacak di backlog.",
            vi: "Ứng dụng tách yêu cầu hoàn tiền khỏi việc hoàn tiền và hoàn tồn thực tế. Yêu cầu ghi lại lý do, phê duyệt và liên kết đến đơn gốc, còn việc hoàn thực tế phụ thuộc vào cách đã thu tiền và hàng có thể bán lại hay không. Tự động hóa sẽ cần hoàn tiền qua cổng thanh toán, nhập lại tồn và quyết định giá lại trong cùng một giao dịch. Hiện tại phê duyệt được ghi trong ứng dụng và một người thực hiện hoàn tiền; tự động hoàn tiền đang được ghi trong backlog."
          }
        }
      ]
    },
    {
      slug: "refund-types-and-steps",
      question: {
        en: "What are the refund types and approval steps?",
        es: "¿Cuáles son los tipos de reembolso y los pasos de aprobación?",
        fr: "Quels sont les types de remboursement et les étapes d'approbation?",
        id: "Apa jenis pengembalian dana dan langkah-langkah persetujuan?",
        vi: "Các loại hoàn tiền và bước phê duyệt là gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A refund can be cash, product, service, or credit, which tells the team what is being returned or compensated. It is bound to a refund category, and that category owns the workflow, so different refund categories can use different approval steps. The default flow is Submit, Review, and Approve; anyone with update permission on the refund can move it, and every transition is logged. The type does not automatically move money or stock — it tells the approver what the manual follow-up must be.",
            es: "Un reembolso puede ser en efectivo, producto, servicio o crédito, lo que le indica al equipo qué se devuelve o se compensa. Está vinculado a una categoría de reembolso y esa categoría es propietaria del flujo de trabajo, por lo que diferentes categorías de reembolso pueden utilizar diferentes pasos de aprobación. El flujo predeterminado es Enviar, Revisar y Aprobar; cualquiera que tenga permiso para actualizar el reembolso puede moverlo y cada transición se registra. El tipo no mueve dinero o acciones automáticamente: le dice al aprobador cuál debe ser el seguimiento manual.",
            fr: "Un remboursement peut être en espèces, produit, service ou crédit, ce qui indique à l'équipe ce qui est retourné ou compensé. Il est lié à une catégorie de remboursement, et cette catégorie possède le flux de travail, de sorte que différentes catégories de remboursement peuvent utiliser différentes étapes d'approbation. Le flux par défaut est Soumettre, Examiner et Approuver; toute personne ayant la permission de mettre à jour le remboursement peut le déplacer, et chaque transition est enregistrée. Le type ne déplace pas automatiquement de l'argent ou des actions — il indique à l'approbateur ce que doit être le suivi manuel.",
            id: "Sebuah pengembalian uang tunai, produk, layanan, atau kredit, yang memberitahu tim apa yang kembali atau kompensasi. Ini terikat pada kategori pengembalian dana, dan kategori itu memiliki alur kerja, sehingga kategori pengembalian uang yang berbeda dapat menggunakan langkah persetujuan yang berbeda. Arus bawaan adalah Kirim, Ulasan, dan Approve; siapa saja dengan izin pembaruan pada pengembalian dana dapat memindahkannya, dan setiap transisi log. Tipe ini tidak secara otomatis memindahkan uang atau stok - ia memberi tahu siapa yang akan mengikuti manual.",
            vi: "Hoàn tiền có thể là tiền mặt, sản phẩm, dịch vụ hoặc tín dụng, cho biết đang trả lại hoặc bồi hoàn điều gì. Yêu cầu gắn với một danh mục hoàn tiền, và danh mục sở hữu quy trình, nên các danh mục hoàn tiền khác nhau có thể dùng bước phê duyệt khác nhau. Quy trình tạo sẵn là Gửi, Xem xét và Duyệt; ai có quyền cập nhật yêu cầu hoàn tiền đều có thể chuyển bước, và mọi lần chuyển đều được ghi log. Loại hoàn tiền không tự động chuyển tiền hay hoàn tồn — nó cho người duyệt biết việc cần làm tiếp theo."
          }
        }
      ]
    }
  ]
}
