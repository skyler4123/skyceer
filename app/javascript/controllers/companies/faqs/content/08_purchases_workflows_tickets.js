export default {
  key: "purchases_workflows_tickets",
  icon: "shopping_cart",
  title: {
    en: "Purchases, workflows & internal tickets",
    vi: "Mua hàng, quy trình & phiếu nội bộ",
    es: "Compras, flujos de trabajo y tickets internos",
    fr: "Achats, workflows et tickets internes",
    id: "Pembelian, alur kerja & tiket internal"
  },
  questions: [
    {
      slug: "purchase-versus-sales-order",
      question: {
        en: "What is a purchase request, and how is it different from a sales order?",
        vi: "Yêu cầu mua hàng là gì và khác đơn bán hàng thế nào?",
        es: "¿Qué es una solicitud de compra y en qué se diferencia de una orden de venta?",
        fr: "Qu'est-ce qu'une demande d'achat, et en quoi est-il différent d'un ordre de vente?",
        id: "Apa permintaan pembelian, dan bagaimana itu berbeda dari pesanan penjualan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A purchase is money going out: an employee asks to buy goods or services for the company, and the request moves through an approval workflow. A sales order is money coming in: a customer buys from you, and the order flows through payment and fulfilment. Purchases have suppliers, needed-by dates, and line items; sales orders have customers, invoices, and stock reservations. Both use line items with price snapshots, but they are separate records with separate permissions.",
            vi: "Mua hàng là tiền đi ra: nhân viên xin mua hàng hoặc dịch vụ cho công ty, và yêu cầu đi qua quy trình phê duyệt. Đơn bán hàng là tiền đi vào: khách mua từ bạn, và đơn đi qua thanh toán và bàn giao. Mua hàng có nhà cung cấp, ngày cần và dòng hàng; đơn bán có khách hàng, hóa đơn và lượng tồn giữ. Cả hai đều dùng dòng hàng có giá sao lưu, nhưng là bản ghi riêng với quyền riêng.",
            es: "Una compra es dinero que sale: un empleado solicita comprar bienes o servicios para la empresa y la solicitud pasa por un flujo de trabajo de aprobación. Un pedido de venta es dinero que ingresa: un cliente le compra y el pedido fluye a través del pago y el cumplimiento. Las compras tienen proveedores, fechas de caducidad y artículos en línea; Los pedidos de venta tienen clientes, facturas y reservas de stock. Ambos utilizan líneas de pedido con instantáneas de precios, pero son registros separados con permisos separados.",
            fr: "Un achat est de l'argent qui sort : un employé demande à acheter des biens ou des services pour l'entreprise, et la demande passe par un processus d'approbation. Un mandat de vente est de l'argent entrant : un client achète auprès de vous, et la commande circule par le paiement et l'exécution. Les achats ont des fournisseurs, des dates requises et des articles en ligne; les commandes ont des clients, des factures et des réservations de stocks. Les deux utilisent des éléments en ligne avec des instantanés de prix, mais ce sont des enregistrements séparés avec des permissions séparées.",
            id: "Pembelian adalah uang yang keluar: seorang karyawan meminta untuk membeli barang atau jasa bagi perusahaan, dan permintaan tersebut bergerak melalui alur kerja persetujuan. Perintah penjualan adalah uang yang datang: pembeli membeli dari Anda, dan pesanan mengalir melalui pembayaran dan pemenuhan. Pembelian memiliki pemasok, kebutuhan-oleh tanggal, dan item baris; pesanan penjualan memiliki pelanggan, faktur, dan pemesanan saham. Keduanya menggunakan item baris dengan snapshot harga, tetapi mereka adalah catatan terpisah dengan izin terpisah."
          }
        }
      ]
    },
    {
      slug: "default-purchase-steps",
      question: {
        en: "What are the default purchase steps?",
        vi: "Các bước mua hàng mặc định là gì?",
        es: "¿Cuáles son los pasos de compra predeterminados?",
        fr: "Quelles sont les étapes d'achat par défaut?",
        id: "Apa langkah pembelian standar?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Each purchase category starts with a workflow named after the category, with four steps: Submit, Manager Approval, Buy, and Complete. A new purchase binds to its category's workflow and starts at Submit with a pending status. Approving a step moves the pointer forward; approving the last step completes the purchase. Your company can edit the step names and order in Workflows, and different purchase categories can use different flows.",
            vi: "Mỗi danh mục mua hàng tạo sẵn một quy trình mang tên danh mục với bốn bước: Gửi, Quản lý duyệt, Mua và Hoàn tất. Đơn mua mới gắn với quy trình của danh mục và bắt đầu ở bước Gửi với trạng thái chờ. Duyệt một bước sẽ đưa con trỏ tiến lên; duyệt bước cuối sẽ hoàn tất đơn mua. Công ty có thể sửa tên và thứ tự bước trong Quy trình, và các danh mục mua hàng khác nhau có thể dùng quy trình khác nhau.",
            es: "Cada categoría de compra comienza con un flujo de trabajo que lleva el nombre de la categoría, con cuatro pasos: Enviar, Aprobación del gerente, Comprar y Completar. Una nueva compra se vincula al flujo de trabajo de su categoría y comienza en Enviar con un estado pendiente. Al aprobar un paso, el puntero avanza; aprobar el último paso completa la compra. Su empresa puede editar los nombres de los pasos y el orden en Flujos de trabajo, y diferentes categorías de compra pueden utilizar diferentes flujos.",
            fr: "Chaque catégorie d'achat commence par un workflow nommé d'après la catégorie, avec quatre étapes : Soumettre, Approbation par le gestionnaire, Acheter et Terminer. Un nouvel achat se lie au workflow de sa catégorie et commence à Soumettre avec un statut en attente. L'approbation d'une étape fait avancer le pointeur; l'approbation de la dernière étape complète l'achat. Votre entreprise peut modifier les noms d'étape et l'ordre dans Workflows, et différentes catégories d'achat peuvent utiliser différents flux.",
            id: "Setiap kategori pembelian dimulai dengan alur kerja bernama sesuai kategori, dengan empat langkah: Tunduklah, Persetujuan Manajer, Beli, dan Lengkap. Pembelian baru mengikat alur kerja kategori dan dimulai di Submit dengan status yang tertunda. Mendekati langkah bergerak pointer ke depan; menyetujui langkah terakhir melengkapi pembelian. Perusahaan Anda dapat menyunting nama langkah dan urutan di Workflow, dan kategori pembelian yang berbeda dapat menggunakan arus yang berbeda."
          }
        }
      ]
    },
    {
      slug: "who-can-approve",
      question: {
        en: "Who can approve, reject, or rework a step?",
        vi: "Ai có thể duyệt, từ chối hoặc trả lại một bước?",
        es: "¿Quién puede aprobar, rechazar o reelaborar un paso?",
        fr: "Qui peut approuver, rejeter ou retravailler une étape?",
        id: "Siapa yang bisa menyetujui, menolak, atau bekerja kembali langkah?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Anyone with update permission on the purchase can move it, regardless of step name. There are no per-step roles: the step names describe the intent, while your permission rules decide access. Rejecting ends the workflow as cancelled; rework sends the record back to an earlier step you choose. The approval log records the actor, outcome, note, and the step it moved from and to, so a step name is never the only evidence of who approved.",
            vi: "Ai có quyền cập nhật đơn mua đều có thể chuyển bước, bất kể tên bước. Không có vai trò riêng cho từng bước: tên bước mô tả ý định, còn quy tắc phân quyền quyết định quyền truy cập. Từ chối sẽ kết thúc quy trình với trạng thái đã hủy; trả lại sẽ đưa bản ghi về một bước trước đó do bạn chọn. Nhật ký phê duyệt ghi người thực hiện, kết quả, ghi chú và bước đi từ đâu đến đâu, nên tên bước không bao giờ là bằng chứng duy nhất về người đã duyệt.",
            es: "Cualquier persona con permiso de actualización de la compra puede moverla, independientemente del nombre del paso. No hay roles por paso: los nombres de los pasos describen la intención, mientras que sus reglas de permiso deciden el acceso. El rechazo finaliza el flujo de trabajo como cancelado; La reelaboración envía el registro de regreso al paso anterior que usted elija. El registro de aprobación registra el actor, el resultado, la nota y el paso desde y hacia, por lo que el nombre del paso nunca es la única evidencia de quién aprobó.",
            fr: "Toute personne avec la permission de mise à jour sur l'achat peut le déplacer, indépendamment du nom de l'étape. Il n'y a pas de rôles par étape : les noms des étapes décrivent l'intention, tandis que vos règles de permission décident de l'accès. Rejeter termine le workflow comme annulé; retravailler renvoie l'enregistrement à une étape plus tôt que vous choisissez. Le registre d'approbation enregistre l'acteur, le résultat, la note et l'étape qu'il a franchie, de sorte qu'un nom d'étape n'est jamais la seule preuve de qui a approuvé.",
            id: "Siapapun dengan izin pembaruan pada pembelian dapat memindahkannya, terlepas dari nama langkah. Tidak ada peran perlangkah: nama langkah menggambarkan maksud, sementara aturan izin Anda memutuskan akses. Menolak akhir alur kerja sebagai dibatalkan; bekerja ulang mengirim rekaman kembali ke langkah sebelumnya yang Anda pilih. Catatan persetujuan mencatat aktor, hasil, catatan, dan langkah itu pindah dari dan ke, sehingga nama langkah tidak pernah menjadi satu-satunya bukti yang disetujui."
          }
        }
      ]
    },
    {
      slug: "purchase-audit-trail",
      question: {
        en: "Where can I see the audit trail?",
        vi: "Xem nhật ký thay đổi ở đâu?",
        es: "¿Dónde puedo ver el registro de auditoría?",
        fr: "Où puis-je voir la piste de vérification?",
        id: "Dimana aku bisa melihat jejak audit?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open the purchase and use its workflow history. Every transition writes a step log with the actor, the outcome (submitted, approved, rejected, or rework), the note, and the from/to steps. The purchase detail also shows the current step and the line items, so you can reconstruct both what was approved and what was bought. Internal tickets keep the same kind of workflow log plus a ticket-specific log for assignment and lifecycle events.",
            vi: "Mở đơn mua và dùng phần lịch sử quy trình. Mỗi lần chuyển bước ghi một log với người thực hiện, kết quả (gửi, duyệt, từ chối hoặc trả lại), ghi chú và bước đi/đến. Chi tiết đơn mua cũng hiện bước hiện tại và các dòng hàng, nên có thể dựng lại cả việc đã duyệt gì và đã mua gì. Phiếu nội bộ giữ cùng loại nhật ký quy trình, thêm nhật ký riêng cho việc gán người và vòng đời phiếu.",
            es: "Abra la compra y utilice su historial de flujo de trabajo. Cada transición escribe un registro de pasos con el actor, el resultado (enviado, aprobado, rechazado o reelaborado), la nota y los pasos desde/hasta. El detalle de la compra también muestra el paso actual y las líneas de pedido, para que pueda reconstruir tanto lo que se aprobó como lo que se compró. Los tickets internos mantienen el mismo tipo de registro de flujo de trabajo más un registro específico del ticket para eventos de asignación y ciclo de vida.",
            fr: "Ouvrez l'achat et utilisez son historique de flux de travail. Chaque transition écrit un journal des étapes avec l'acteur, le résultat (présenté, approuvé, rejeté ou retravaillé), la note et les étapes de/à. Le détail d'achat montre également l'étape actuelle et les articles de ligne, de sorte que vous pouvez reconstruire à la fois ce qui a été approuvé et ce qui a été acheté. Les tickets internes conservent le même type de journal de flux de travail ainsi qu'un journal spécifique pour les événements d'affectation et de cycle de vie.",
            id: "Buka pembelian dan gunakan riwayat alur kerjanya. Setiap transisi menulis sebuah log langkah dengan aktor, hasil (diberikan, disetujui, ditolak, atau ditolak), catatan, dan dari / ke langkah-langkah. Rincian pembelian juga menunjukkan langkah saat ini dan item baris, sehingga Anda dapat merekonstruksi baik apa yang disetujui dan apa yang dibeli. Tiket internal menyimpan jenis log alur kerja yang sama ditambah log tiket spesifik untuk penempatan dan kejadian lifecycle."
          }
        }
      ]
    },
    {
      slug: "purchase-completion-stock",
      question: {
        en: "What happens when a purchase is completed?",
        vi: "Điều gì xảy ra khi đơn mua hoàn tất?",
        es: "¿Qué sucede cuando se completa una compra?",
        fr: "Que se passe-t-il lorsqu'un achat est terminé?",
        id: "Apa yang terjadi ketika pembelian selesai?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The final workflow approval triggers the stock bridge: the app creates a received Stock Import and add rows in the destination warehouse ledger, so on hand increases through the normal stock services rather than a direct write. The purchase must have a destination warehouse and at least one line with a product for the bridge to land goods. The purchase then shows as completed, and the stock import is visible in the warehouse's inbound history.",
            vi: "Lần duyệt cuối của quy trình kích hoạt cầu nối tồn kho: ứng dụng tạo một phiếu nhập đã nhận và các dòng add trong sổ kho đích, nên tồn thực tăng qua các dịch vụ tồn kho chuẩn thay vì ghi trực tiếp. Đơn mua phải có kho đích và ít nhất một dòng có sản phẩm thì hàng mới vào được. Sau đó đơn mua hiện là đã hoàn tất, và phiếu nhập xuất hiện trong lịch sử nhập của kho.",
            es: "La aprobación final del flujo de trabajo activa el puente de existencias: la aplicación crea una importación de existencias recibida y agrega filas en el libro mayor del almacén de destino, de modo que las existencias disponibles aumentan a través de los servicios de existencias normales en lugar de una escritura directa. La compra debe contar con un almacén de destino y al menos una línea con producto para el puente a tierra de mercancías. Luego, la compra se muestra como completada y la importación de stock es visible en el historial de entrada del almacén.",
            fr: "L'approbation finale du workflow déclenche le pont de stock : l'application crée une importation de stock reçue et ajoute des lignes dans le grand livre de l'entrepôt de destination, donc en main augmente à travers les services de stock normaux plutôt qu'une écriture directe. L'achat doit avoir un entrepôt de destination et au moins une ligne avec un produit pour le pont de marchandises terrestres. L'achat apparaît alors comme terminé, et l'importation de stock est visible dans l'historique d'entrée de l'entrepôt.",
            id: "Persetujuan akhir mengalir memicu jembatan saham: aplikasi menciptakan impor saham yang diterima dan menambahkan baris di buku besar gudang tujuan, sehingga di tangan meningkat melalui layanan saham normal daripada menulis langsung. Pembelian harus memiliki tujuan gudang dan setidaknya satu baris dengan produk untuk jembatan untuk barang tanah. Pembelian kemudian menunjukkan seperti selesai, dan impor saham terlihat dalam sejarah inbound gudang."
          }
        }
      ]
    },
    {
      slug: "purchase-did-not-increase-stock",
      question: {
        en: "Why didn’t stock increase after final approval?",
        vi: "Vì sao duyệt bước cuối mà tồn kho không tăng?",
        es: "¿Por qué no aumentaron las existencias después de la aprobación final?",
        fr: "Pourquoi n'a-t-on pas augmenté le stock après l'approbation finale?",
        id: "Kenapa saham tidak meningkat setelah persetujuan terakhir?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Check four things: the purchase is really on its final step and completed, it has a destination warehouse, at least one line has a product, and the stock bridge has not already run for that line. A purchase with only free-text items or no warehouse can complete without creating stock. If the goods were received in a different warehouse, the increase is there, not in the warehouse you are looking at. The purchase detail and the warehouse inbound list are the two places to compare.",
            vi: "Kiểm tra bốn điều: đơn mua thực sự ở bước cuối và đã hoàn tất, có kho đích, ít nhất một dòng có sản phẩm, và cầu nối tồn kho chưa chạy cho dòng đó. Đơn chỉ có mặt hàng nhập tay hoặc không có kho vẫn hoàn tất mà không tạo tồn. Nếu hàng được nhận ở kho khác, phần tăng nằm ở đó chứ không phải kho bạn đang xem. Chi tiết đơn mua và danh sách nhập của kho là hai nơi để đối chiếu.",
            es: "Verifique cuatro cosas: la compra realmente está en su último paso y completada, tiene un almacén de destino, al menos una línea tiene un producto y el puente de stock aún no se ha ejecutado para esa línea. Una compra con solo artículos de texto libre o sin almacén se puede completar sin crear stock. Si la mercancía se recibió en otro almacén, el aumento está ahí, no en el almacén que estás mirando. El detalle de la compra y la lista de entradas al almacén son los dos lugares para comparar.",
            fr: "Vérifiez quatre choses: l'achat est vraiment sur sa dernière étape et terminé, il a un entrepôt de destination, au moins une ligne a un produit, et le pont de stock n'a pas déjà couru pour cette ligne. Un achat avec seulement des articles en texte libre ou aucun entrepôt peut se terminer sans créer de stock. Si les marchandises ont été reçues dans un entrepôt différent, l'augmentation est là, pas dans l'entrepôt que vous regardez. Les détails d'achat et la liste d'entrée de l'entrepôt sont les deux endroits à comparer.",
            id: "Periksa empat hal: pembelian benar-benar pada langkah akhir dan menyelesaikan, memiliki gudang tujuan, setidaknya satu baris memiliki produk, dan jembatan saham belum berjalan untuk baris itu. Pembelian hanya dengan teks gratis atau tidak ada gudang dapat lengkap tanpa membuat saham. Jika barang yang diterima di gudang yang berbeda, peningkatan ada di sana, tidak di gudang yang Anda lihat. Detail pembelian dan daftar inbound gudang adalah dua tempat untuk dibandingkan."
          }
        }
      ]
    },
    {
      slug: "edit-workflow",
      question: {
        en: "How do I edit a workflow, and why is it bound to a category?",
        vi: "Làm sao sửa quy trình và vì sao nó gắn với danh mục?",
        es: "¿Cómo edito un flujo de trabajo y por qué está vinculado a una categoría?",
        fr: "Comment puis-je modifier un workflow, et pourquoi est-il lié à une catégorie?",
        id: "Bagaimana cara mengubah alur kerja, dan mengapa terikat pada kategori?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Workflows, choose the workflow, and edit its name or step list; each category owns exactly one workflow. The category is the bridge because it already owns the record's fields and table layout: one category means one consistent process. Records keep their current step and audit history, while the workflow definition changes for the category. Use rework or a new record when a live item must follow a different path.",
            vi: "Mở Quy trình, chọn quy trình và sửa tên hoặc danh sách bước; mỗi danh mục sở hữu đúng một quy trình. Danh mục là cầu nối vì nó đã sở hữu trường và bố cục bảng của bản ghi: một danh mục nghĩa là một quy trình nhất quán. Bản ghi giữ bước hiện tại và lịch sử, còn định nghĩa quy trình thay đổi cho danh mục. Dùng trả lại hoặc tạo bản ghi mới khi một mục đang sống phải đi theo đường khác.",
            es: "Abra Flujos de trabajo, elija el flujo de trabajo y edite su nombre o lista de pasos; cada categoría posee exactamente un flujo de trabajo. La categoría es el puente porque ya posee los campos del registro y el diseño de la tabla: una categoría significa un proceso consistente. Los registros mantienen su historial de auditoría y pasos actuales, mientras que la definición del flujo de trabajo cambia para la categoría. Utilice reelaboración o un nuevo registro cuando un elemento activo deba seguir una ruta diferente.",
            fr: "Ouvrez les flux de travail, choisissez le flux de travail et modifiez sa liste de noms ou d'étapes ; chaque catégorie possède exactement un flux de travail. La catégorie est le pont parce qu'elle possède déjà les champs de l'enregistrement et la mise en page de la table : une catégorie signifie un processus cohérent. Les dossiers conservent leur étape actuelle et leur historique de vérification, tandis que la définition du flux de travail change pour la catégorie. Utilisez un retravail ou un nouvel enregistrement lorsqu'un objet en direct doit suivre un chemin différent.",
            id: "Buka Workflow, pilih alur kerja, dan sunting namanya atau daftar langkah; setiap kategori memiliki tepat satu alur kerja. Kategori ini adalah jembatan karena sudah memiliki bidang dan tata letak tabel rekaman: satu kategori berarti satu proses yang konsisten. Catatan menyimpan langkah dan riwayat audit mereka saat ini, sementara definisi proses kerja berubah untuk kategori tersebut. Gunakan rework atau record baru ketika butir hidup harus mengikuti path yang berbeda."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Workflows", vi: "Mở Quy trình" }, path: "company_workflows_path" }
          ]
        }
      ]
    },
    {
      slug: "internal-ticket",
      question: {
        en: "What is an internal Ticket?",
        vi: "Phiếu nội bộ là gì?",
        es: "¿Qué es un Ticket interno?",
        fr: "Qu'est-ce qu'un Ticket interne ?",
        id: "Apa itu tiket internal?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "An internal Ticket is an employee issue tracker inside your company: an IT request, a maintenance problem, an internal approval, or a task that needs an owner. It belongs to a category, follows that category's ticket workflow, and supports an assignee, comments, and a lifecycle log. It is not a support ticket to us; for that, use the Help Center. The two share workflow machinery but serve different audiences.",
            vi: "Phiếu nội bộ là công cụ theo dõi vấn đề của nhân viên trong công ty: yêu cầu IT, sự cố bảo trì, phê duyệt nội bộ hoặc công việc cần người phụ trách. Phiếu thuộc một danh mục, theo quy trình phiếu của danh mục đó, và hỗ trợ người được gán, bình luận và nhật ký vòng đời. Đây không phải phiếu hỗ trợ gửi ứng dụng; muốn gửi ứng dụng, dùng Trung tâm hỗ trợ. Hai loại dùng chung máy quy trình nhưng phục vụ đối tượng khác nhau.",
            es: "Un ticket interno es un rastreador de problemas de los empleados dentro de su empresa: una solicitud de TI, un problema de mantenimiento, una aprobación interna o una tarea que necesita un propietario. Pertenece a una categoría, sigue el flujo de trabajo de tickets de esa categoría y admite un asignado, comentarios y un registro del ciclo de vida. No es un ticket de soporte para nosotros; para eso, use el Centro de ayuda. Los dos comparten maquinaria de flujo de trabajo pero atienden a públicos diferentes.",
            fr: "Un Billet interne est un traqueur de problèmes d'employé dans votre entreprise: une demande de TI, un problème de maintenance, une approbation interne, ou une tâche qui nécessite un propriétaire. Il appartient à une catégorie, suit le flux de travail du ticket de cette catégorie, et prend en charge un cessionnaire, des commentaires et un journal du cycle de vie. Ce n'est pas un ticket de support pour nous; pour cela, utilisez le Centre d'aide. Les deux se partagent des mécanismes de flux de travail mais servent différents publics.",
            id: "Tiket internal adalah alat pelacak karyawan di dalam perusahaan Anda: permintaan IT, masalah pemeliharaan, persetujuan internal, atau tugas yang membutuhkan pemilik. Ini termasuk dalam kategori, mengikuti alur kerja tiket kategori itu, dan mendukung sebuah assignee, komentar, dan log seumur hidup. Ini bukan tiket dukungan bagi kita; untuk itu, gunakan Pusat Bantuan. Dua mesin yang bekerja bersama tapi melayani penonton yang berbeda."
          }
        }
      ]
    },
    {
      slug: "suppliers",
      question: {
        en: "How do suppliers fit into purchases?",
        vi: "Nhà cung cấp liên quan đến mua hàng thế nào?",
        es: "¿Cómo encajan los proveedores en las compras?",
        fr: "Comment les fournisseurs s'intègrent-ils dans les achats?",
        id: "Bagaimana pemasok cocok dengan pembelian?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A supplier is a company-scoped record you can attach to a purchase, set as a product's default supplier, and use when the Inventory console creates a reorder. It keeps purchasing history tied to a real party instead of a free-text name. Suppliers do not log in and do not receive a portal in this version; they are reference data for your team. If a supplier is missing at reorder time, the app falls back to the product default or asks you to pick one.",
            vi: "Nhà cung cấp là bản ghi trong công ty mà bạn có thể gắn vào đơn mua, đặt làm nhà cung cấp mặc định của sản phẩm, và dùng khi màn hình Inventory tạo đơn đặt lại. Nó giữ lịch sử mua hàng gắn với một bên thật thay vì tên nhập tay. Nhà cung cấp không đăng nhập và không có cổng riêng trong phiên bản này; đây là dữ liệu tham chiếu cho nhóm của bạn. Nếu thiếu nhà cung cấp khi đặt lại, ứng dụng dùng mặc định của sản phẩm hoặc yêu cầu bạn chọn.",
            es: "Un proveedor es un registro con ámbito de empresa que puede adjuntar a una compra, establecer como proveedor predeterminado de un producto y utilizar cuando la consola de Inventario crea un nuevo pedido. Mantiene el historial de compras vinculado a una fiesta real en lugar de a un nombre de texto libre. Los proveedores no inician sesión y no reciben un portal en esta versión; son datos de referencia para tu equipo. Si falta un proveedor en el momento de realizar el pedido, la aplicación recurre al producto predeterminado o le pide que elija uno.",
            fr: "Un fournisseur est un enregistrement d'entreprise que vous pouvez attacher à un achat, définir comme fournisseur par défaut d'un produit, et utiliser lorsque la console d'inventaire crée une nouvelle commande. Il continue d'acheter l'historique lié à une vraie fête au lieu d'un nom de texte libre. Les fournisseurs ne se connectent pas et ne reçoivent pas de portail dans cette version; ce sont des données de référence pour votre équipe. Si un fournisseur manque au moment de la nouvelle commande, l'application revient au produit par défaut ou vous demande de le choisir.",
            id: "Pemasok adalah rekaman company- scoped Anda dapat melampirkan ke pembelian, diatur sebagai pemasok baku produk, dan gunakan ketika Konsol Inventaris menciptakan reorder. Ini terus membeli sejarah terikat pada pesta nyata bukan nama teks bebas. Pemasok tidak log in dan tidak menerima portal dalam versi ini; mereka adalah data referensi untuk tim Anda. Jika pemasok hilang pada waktu reorder, aplikasi jatuh kembali ke bawaan produk atau meminta Anda untuk memilih satu."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Suppliers", vi: "Mở Nhà cung cấp" }, path: "company_suppliers_path" }
          ]
        }
      ]
    }
  ]
}
