export default {
  key: "discounts_tax",
  icon: "sell",
  title: {
    en: "Discounts & tax",
    es: "Descuentos e impuestos",
    fr: "Réductions et taxes",
    id: "Diskon & pajak",
    vi: "Giảm giá & thuế"
  },
  questions: [
    {
      slug: "campaign-versus-code",
      question: {
        en: "What is a discount campaign vs a discount code?",
        es: "¿Qué es una campaña de descuento frente a un código de descuento?",
        fr: "Qu'est-ce qu'une campagne de rabais ou un code de rabais?",
        id: "Apa artinya diskon kampanye vs kode diskon?",
        vi: "Chiến dịch giảm giá và mã giảm giá khác nhau thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A campaign is the rule: fixed amount or percentage, validity window, optional budget, and a prefix. A code is one single-use coupon generated under that campaign. The campaign decides whether a code can be applied; the code records which order, customer, employee, and invoice used it. You can pause a campaign without deleting its codes, and you can see every code's state in the campaign detail.",
            es: "Una campaña es la regla: monto o porcentaje fijo, ventana de validez, presupuesto opcional y un prefijo. Un código es un cupón de un solo uso generado en esa campaña. La campaña decide si se puede aplicar un código; el código registra qué orden, cliente, empleado y factura lo utilizaron. Puede pausar una campaña sin eliminar sus códigos y puede ver el estado de cada código en los detalles de la campaña.",
            fr: "Une campagne est la règle : montant fixe ou pourcentage, fenêtre de validité, budget optionnel et préfixe. Un code est un coupon unique généré dans le cadre de cette campagne. La campagne décide si un code peut être appliqué; le code enregistre la commande, le client, l'employé et la facture utilisée. Vous pouvez arrêter une campagne sans supprimer ses codes, et vous pouvez voir l'état de chaque code dans le détail de la campagne.",
            id: "Kampanye adalah aturan: jumlah atau persentase tetap, jendela validitas, anggaran opsional, dan awalan. Sebuah kode adalah satu single-use kupon yang dihasilkan di bawah kampanye itu. Kampanye ini memutuskan apakah sebuah kode dapat diterapkan; catatan kode yang memesan, pelanggan, karyawan, dan faktur yang menggunakannya. Anda dapat menghentikan kampanye tanpa menghapus kodenya, dan Anda dapat melihat setiap kode dalam detail kampanye.",
            vi: "Chiến dịch là quy tắc: giảm số tiền cố định hoặc phần trăm, thời gian hiệu lực, ngân sách tùy chọn và tiền tố. Mã là một phiếu dùng một lần được tạo dưới chiến dịch đó. Chiến dịch quyết định mã có được áp dụng hay không; mã ghi lại đơn hàng, khách hàng, nhân viên và hóa đơn đã dùng. Bạn có thể tạm dừng chiến dịch mà không xóa các mã, và xem trạng thái từng mã trong chi tiết chiến dịch."
          }
        }
      ]
    },
    {
      slug: "create-campaign-and-codes",
      question: {
        en: "How do I create a campaign and generate codes?",
        es: "¿Cómo creo una campaña y genero códigos?",
        fr: "Comment créer une campagne et générer des codes ?",
        id: "Bagaimana saya membuat kampanye dan menghasilkan kode?",
        vi: "Làm sao tạo chiến dịch và tạo mã?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Discounts, create a campaign with its type, value, prefix, validity window, and optional budget, then choose how many codes to generate. The app creates unique prefix-based codes in bulk and shows them in the campaign detail, where you can copy or export them. A code is single-use per company and cannot be reused after it is consumed. Keep the campaign active only while you want codes to be redeemable.",
            es: "Abra Descuentos, cree una campaña con su tipo, valor, prefijo, ventana de validez y presupuesto opcional, luego elija cuántos códigos generar. La aplicación crea códigos únicos basados ​​en prefijos de forma masiva y los muestra en los detalles de la campaña, donde puede copiarlos o exportarlos. Un código es de un solo uso por empresa y no se puede reutilizar una vez consumido. Mantenga la campaña activa solo mientras desee que los códigos sean canjeables.",
            fr: "Ouvrez les réductions, créez une campagne avec son type, sa valeur, son préfixe, sa fenêtre de validité et son budget optionnel, puis choisissez le nombre de codes à générer. L'application crée des codes préfixes uniques en vrac et les montre dans le détail de la campagne, où vous pouvez les copier ou les exporter. Un code est à usage unique par entreprise et ne peut être réutilisé après sa consommation. Gardez la campagne active seulement pendant que vous voulez que les codes soient échangeables.",
            id: "Buka Discount, buat sebuah kampanye dengan tipe, nilai, awalan, jendela validitas, dan anggaran opsional, lalu pilih berapa banyak kode untuk dihasilkan. Aplikasi ini menciptakan kode berbasis prefix-unik dalam jumlah besar dan menunjukkan mereka dalam detail kampanye, di mana Anda dapat menyalin atau mengekspor mereka. Kode tunggal-gunakan per perusahaan dan tidak dapat digunakan kembali setelah dikonsumsi. Tetap aktifkan kampanye hanya saat kau ingin kode untuk diperbaiki.",
            vi: "Mở Giảm giá, tạo chiến dịch với loại, giá trị, tiền tố, thời gian hiệu lực và ngân sách tùy chọn, sau đó chọn số lượng mã cần tạo. Ứng dụng tạo hàng loạt mã duy nhất theo tiền tố và hiển thị trong chi tiết chiến dịch, nơi bạn có thể sao chép hoặc xuất. Mã dùng một lần cho mỗi công ty và không thể dùng lại sau khi đã tiêu thụ. Chỉ để chiến dịch hoạt động khi bạn muốn mã còn dùng được."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Discounts", vi: "Mở Giảm giá" }, path: "company_discount_groups_path" }
          ]
        }
      ]
    },
    {
      slug: "discount-statuses",
      question: {
        en: "What do unused, pending, used, and expired mean?",
        es: "¿Qué significan no utilizados, pendientes, usados y caducados?",
        fr: "Que signifie non utilisé, en attente, utilisé et expiré?",
        id: "Apa artinya tak terpakai, tertunda, digunakan, dan berakhir?",
        vi: "Trạng thái chưa dùng, đang giữ, đã dùng và hết hạn có ý nghĩa gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Unused means the code is available. Pending means POS reserved it on an open order but the invoice is not paid yet. Used means the invoice was paid and the code is consumed. Expired is a stored state for a code past its window; enforcement today happens when someone tries to apply the code, not by an automatic sweep. A pending code can return to unused if the order is voided or the payment is cancelled.",
            es: "No utilizado significa que el código está disponible. Pendiente significa que POS lo reservó en un pedido abierto pero la factura aún no está pagada. Usado significa que se pagó la factura y se consume el código. Caducado es un estado almacenado para un código más allá de su ventana; Hoy en día, la aplicación del código ocurre cuando alguien intenta aplicar el código, no mediante un barrido automático. Un código pendiente puede volver a no usarse si se anula el pedido o se cancela el pago.",
            fr: "Non utilisé signifie que le code est disponible. En attente signifie que POS l'a réservé sur une commande ouverte mais la facture n'est pas encore payée. Utilisé signifie que la facture a été payée et le code est consommé. Expiré est un état stocké pour un code passé sa fenêtre; l'exécution se produit aujourd'hui lorsque quelqu'un essaie d'appliquer le code, pas par un balayage automatique. Un code en attente peut revenir à non utilisé si la commande est annulée ou si le paiement est annulé.",
            id: "Tidak digunakan berarti kode tersedia. Menunggu berarti POS memesan itu pada urutan terbuka tapi faktur belum dibayar. Digunakan berarti faktur dibayar dan kode dikonsumsi. Masa lalu adalah negara tersimpan untuk kode masa lalu jendelanya; penegakan hari ini terjadi ketika seseorang mencoba untuk menerapkan kode, bukan oleh menyapu otomatis. Sebuah kode tertunda dapat kembali ke tidak digunakan jika perintah dibatalkan atau pembayaran dibatalkan.",
            vi: "Chưa dùng nghĩa là mã còn khả dụng. Đang giữ nghĩa là POS đã giữ mã trên một đơn đang mở nhưng hóa đơn chưa thanh toán. Đã dùng nghĩa là hóa đơn đã thanh toán và mã đã bị tiêu thụ. Hết hạn là trạng thái lưu trữ cho mã đã quá thời gian; việc thực thi hiện diễn ra khi có người áp dụng mã, không phải bằng tiến trình quét tự động. Mã đang giữ có thể trở về chưa dùng nếu đơn bị hủy hoặc thanh toán bị hủy."
          }
        }
      ]
    },
    {
      slug: "code-stopped-working",
      question: {
        en: "Why did a code stop working?",
        es: "¿Por qué un código dejó de funcionar?",
        fr: "Pourquoi un code a arrêté de fonctionner ?",
        id: "Mengapa kode berhenti bekerja?",
        vi: "Vì sao một mã đã ngừng hoạt động?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Check the campaign first: it must be active, inside its start and end window, and under its budget. Then check the code: it must still be unused, and the order currency must match the campaign currency. A code that is pending on another open order is not available, and a code that was used cannot be applied again. If all of those look correct, confirm the order has a non-zero subtotal and that the code belongs to this company.",
            es: "Primero revisa la campaña: debe estar activa, dentro de su ventana de inicio y fin, y por debajo de su presupuesto. Luego verifique el código: aún debe estar sin usar y la moneda del pedido debe coincidir con la moneda de la campaña. Un código que está pendiente en otra orden abierta no está disponible y un código que se utilizó no se puede volver a aplicar. Si todo parece correcto, confirme que el pedido tenga un subtotal distinto de cero y que el código pertenezca a esta empresa.",
            fr: "Vérifiez d'abord la campagne : elle doit être active, dans sa fenêtre de début et de fin, et sous son budget. Ensuite, vérifiez le code : il doit toujours être inutilisé, et la devise de la commande doit correspondre à la devise de la campagne. Un code en attente sur une autre commande ouverte n'est pas disponible, et un code qui a été utilisé ne peut plus être appliqué. Si tous ces look correct, confirmez que la commande a un sous-total non zéro et que le code appartient à cette société.",
            id: "Periksa kampanye pertama: itu harus aktif, di dalam awal dan akhir jendela, dan di bawah anggaran. Kemudian periksa kode: masih harus tidak digunakan, dan mata uang order harus cocok dengan mata uang kampanye. Sebuah kode yang tertunda pada urutan terbuka lain tidak tersedia, dan kode yang digunakan tidak dapat diterapkan lagi. Jika semua itu terlihat benar, konfirmasikan urutan memiliki subtotal bukan nol dan kode tersebut milik perusahaan ini.",
            vi: "Kiểm tra chiến dịch trước: chiến dịch phải đang hoạt động, trong thời gian bắt đầu và kết thúc, và chưa vượt ngân sách. Sau đó kiểm tra mã: mã phải còn chưa dùng, và tiền tệ của đơn phải khớp tiền tệ chiến dịch. Mã đang được giữ trên một đơn mở khác thì không khả dụng, và mã đã dùng không thể áp dụng lại. Nếu mọi thứ có vẻ đúng, hãy xác nhận đơn có tạm tính lớn hơn 0 và mã thuộc đúng công ty này."
          }
        }
      ]
    },
    {
      slug: "discount-on-void-refund",
      question: {
        en: "What happens to a code when a sale is voided or refunded?",
        es: "¿Qué sucede con un código cuando se anula o reembolsa una venta?",
        fr: "Qu'advient-il d'un code lorsqu'une vente est annulée ou remboursée?",
        id: "Apa yang terjadi dengan kode ketika penjualan dibatalkan atau didanai kembali?",
        vi: "Mã giảm giá ra sao khi đơn bị hủy hoặc hoàn tiền?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A reserved code is released when the order is voided, when the payment is cancelled, or when a QR payment is abandoned before confirmation. A consumed code is reverted if a paid invoice later leaves the paid state through the refund or void path, and the campaign budget is refunded at the same time. The code then becomes available again unless its campaign window or budget no longer allows it.",
            es: "Se libera un código reservado cuando se anula el pedido, cuando se cancela el pago o cuando se abandona un pago QR antes de la confirmación. Un código consumido se revierte si una factura pagada sale posteriormente del estado pagado a través de la ruta de reembolso o anulación, y el presupuesto de la campaña se reembolsa al mismo tiempo. Luego, el código vuelve a estar disponible a menos que la ventana de campaña o el presupuesto ya no lo permitan.",
            fr: "Un code réservé est publié lorsque la commande est annulée, lorsque le paiement est annulé ou lorsqu'un paiement QR est abandonné avant confirmation. Un code consommé est retourné si une facture payée par la suite quitte l'État payé par la voie du remboursement ou du vide, et le budget de la campagne est remboursé en même temps. Le code devient alors disponible de nouveau à moins que sa fenêtre de campagne ou son budget ne l'autorise plus.",
            id: "Kode reserved dirilis ketika perintah dibatalkan, ketika pembayaran dibatalkan, atau ketika pembayaran QR ditinggalkan sebelum konfirmasi. Sebuah kode konsumsi dikembalikan jika faktur dibayar kemudian meninggalkan negara dibayar melalui pengembalian atau jalur void, dan anggaran kampanye didanai kembali pada saat yang sama. Kode tersebut kemudian menjadi tersedia kembali kecuali jendela kampanye atau anggaran tidak lagi mengizinkannya.",
            vi: "Mã đang giữ sẽ được giải phóng khi đơn bị hủy, khi thanh toán bị hủy, hoặc khi thanh toán QR bị bỏ trước khi xác nhận. Mã đã tiêu thụ sẽ được hoàn lại nếu hóa đơn đã thanh toán sau đó rời trạng thái đã thanh toán qua đường hoàn tiền hoặc hủy, và ngân sách chiến dịch cũng được hoàn tương ứng. Mã sau đó trở lại khả dụng trừ khi thời gian hoặc ngân sách chiến dịch không còn cho phép."
          }
        }
      ]
    },
    {
      slug: "set-pos-tax-rate",
      question: {
        en: "Where do I set the tax rates used by POS?",
        es: "¿Dónde configuro las tasas impositivas utilizadas por POS?",
        fr: "Où dois-je fixer les taux d'imposition utilisés par le POS?",
        id: "Dimana aku mengatur pajak yang digunakan oleh POS?",
        vi: "Đặt các mức thuế POS dùng ở đâu?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Tax → Tax Codes and add each rate you charge. Choose whether prices using that code already include the tax or whether it is added on top. Then assign a code on each product or service page. Tax Config owns only the company default, used when an item has no code of its own. POS reads the item's code, snapshots the rate and treatment per line, and groups tax by code on the receipt, so a later rate change never rewrites an old sale.",
            es: "Abra Impuestos → Códigos impositivos y agregue cada tasa que cobre. Elige si los precios que utilizan ese código ya incluyen el impuesto o si se añade encima. Luego asigne un código en cada página de producto o servicio. Tax Config posee solo el valor predeterminado de la empresa, que se utiliza cuando un artículo no tiene código propio. POS lee el código del artículo, toma instantáneas de la tarifa y el tratamiento por línea y agrupa los impuestos por código en el recibo, de modo que un cambio de tarifa posterior nunca reescribe una venta anterior.",
            fr: "Ouvrez Tax → Codes fiscaux et ajoutez chaque taux que vous facturez. Choisissez si les prix en utilisant ce code incluent déjà la taxe ou si elle est ajoutée en haut. Ensuite, assignez un code sur chaque page de produit ou de service. Tax Config n'est propriétaire que du défaut de l'entreprise, utilisé lorsqu'un article n'a pas de code propre. POS lit le code de l'article, photographie le taux et le traitement par ligne, et groupe la taxe par code sur le reçu, donc un changement de taux ultérieur ne réécrit jamais une ancienne vente.",
            id: "Buka Kode Pajak Pajak dan tambahkan setiap tingkat yang Anda isi. Pilih apakah harga memakai kode tersebut sudah termasuk pajak atau apakah itu ditambahkan di atas. Kemudian menetapkan kode pada setiap halaman produk atau layanan. Config pajak hanya memiliki standar perusahaan, digunakan ketika sebuah item tidak memiliki kode sendiri. POS membaca kode item, snapshots rate dan pengobatan per baris, dan kelompok pajak per kode pada penerimaan, sehingga perubahan tingkat kemudian tidak pernah menulis ulang penjualan lama.",
            vi: "Mở Thuế → Mã thuế và thêm từng mức thuế bạn thu. Chọn giá dùng mã đó đã bao gồm thuế hay thuế được cộng thêm. Sau đó gán mã trên trang từng sản phẩm hoặc dịch vụ. Cấu hình thuế chỉ quản lý mức mặc định của công ty, dùng khi mục chưa có mã riêng. POS đọc mã của mục, sao lưu mức và cách tính theo từng dòng, rồi nhóm thuế theo mã trên biên lai, nên đổi thuế sau này không viết lại đơn cũ."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Tax Codes", vi: "Mở Mã thuế" }, path: "company_tax_codes_path" },
            { label: { en: "Open Tax Config", vi: "Mở Cấu hình thuế" }, path: "company_tax_config_path" }
          ]
        }
      ]
    },
    {
      slug: "tax-data",
      question: {
        en: "What is Tax Data, and which documents does it include?",
        es: "¿Qué son los Datos Fiscales y qué documentos incluyen?",
        fr: "Qu'est-ce que les données fiscales et quels documents comprennent-elles?",
        id: "Apa itu Data Pajak, dan dokumen mana yang termasuk?",
        vi: "Dữ liệu thuế là gì và gồm những chứng từ nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Tax Data is a read-only reporting surface for the documents selected in Tax Config: sales invoices, purchases, and stock exports. It shows the period totals, the detail lists, and a Tax collected by code table built from the invoice tax snapshots. Filters use the configured date basis, excluded statuses, and branches. It is not a tax filing engine and does not calculate jurisdiction-specific rules; it helps you collect the figures your accountant needs. Change the sources in Tax Config if a document type should not appear.",
            es: "Los datos fiscales son una superficie de informes de solo lectura para los documentos seleccionados en Tax Config: facturas de ventas, compras y exportaciones de existencias. Muestra los totales del período, las listas detalladas y una tabla de impuestos recaudados por código creada a partir de las instantáneas de impuestos de la factura. Los filtros utilizan la fecha configurada, los estados excluidos y las sucursales. No es un motor de declaración de impuestos y no calcula reglas específicas de cada jurisdicción; le ayuda a recopilar las cifras que su contador necesita. Cambie las fuentes en Tax Config si un tipo de documento no debe aparecer.",
            fr: "Tax Data est une surface de déclaration en lecture seule pour les documents sélectionnés dans Tax Config : factures de vente, achats et exportations de stocks. Il montre les totaux de la période, les listes de détail, et une taxe perçue par table de code construite à partir des instantanés de taxe sur les factures. Les filtres utilisent la base de date configurée, les statuts exclus et les branches. Il ne s'agit pas d'un moteur de déclaration d'impôt et ne calcule pas les règles propres à une juridiction; il vous aide à recueillir les chiffres dont votre comptable a besoin. Modifier les sources dans Tax Config si un type de document ne doit pas apparaître.",
            id: "Data pajak adalah satu-satunya bacaan yang melaporkan permukaan untuk dokumen yang dipilih dalam Config Tax: faktur penjualan, pembelian, dan ekspor saham. Ini menunjukkan total periode, daftar detail, dan Tax yang dikumpulkan oleh tabel kode dibangun dari napshot pajak faktur. Penyaring menggunakan dasar tanggal yang dikonfigurasi, status yang dikeluarkan, dan percabangan. Ini bukan mesin pengajuan pajak dan tidak menghitung aturan-aturan spesifik; ini membantu Anda mengumpulkan angka yang diperlukan akuntan Anda. Mengubah sumber dalam Konfigurasi Tax jika sebuah tipe dokumen seharusnya tidak muncul.",
            vi: "Dữ liệu thuế là bề mặt báo cáo chỉ đọc cho các chứng từ được chọn trong Cấu hình thuế: hóa đơn bán hàng, mua hàng và xuất kho. Trang hiển thị tổng theo giai đoạn, danh sách chi tiết và bảng Thuế đã thu theo mã lấy từ bản sao lưu thuế trên hóa đơn. Bộ lọc dùng cơ sở ngày, trạng thái loại trừ và chi nhánh đã cấu hình. Đây không phải công cụ khai thuế và không tự tính quy tắc riêng của từng khu vực; trang giúp bạn thu thập số liệu kế toán cần. Hãy đổi nguồn trong Cấu hình thuế nếu một loại chứng từ không nên xuất hiện."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Tax Data", vi: "Mở Dữ liệu thuế" }, path: "company_tax_path" }
          ]
        }
      ]
    },
    {
      slug: "per-product-tax",
      question: {
        en: "Can different products use different tax rates?",
        es: "¿Pueden diferentes productos utilizar diferentes tipos impositivos?",
        fr: "Différents produits peuvent-ils utiliser des taux d'imposition différents?",
        id: "Dapatkah produk yang berbeda menggunakan tingkat pajak yang berbeda?",
        vi: "Các sản phẩm khác nhau có thể dùng mức thuế khác nhau không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Yes. Create each rate under Tax → Tax Codes, then assign a code to each product or service. A sale can mix rates, and each code says whether its price includes tax or tax is added on top. The company default covers items without a code. The receipt groups tax by code and keeps the snapshot it charged, even if you later edit the code.",
            es: "Sí. Cree cada tasa en Impuestos → Códigos impositivos, luego asigne un código a cada producto o servicio. Una venta puede mezclar tarifas y cada código dice si su precio incluye impuestos o si el impuesto se agrega encima. El valor predeterminado de la empresa cubre artículos sin código. El recibo agrupa los impuestos por código y mantiene la instantánea de los cargos, incluso si luego edita el código.",
            fr: "Oui. Créer chaque taux sous Tax → Codes fiscaux, puis attribuer un code à chaque produit ou service. Une vente peut mélanger les taux, et chaque code indique si son prix inclut la taxe ou la taxe est ajoutée en plus. La société par défaut couvre les éléments sans code. Le reçu regroupe la taxe par code et conserve l'instantané qu'il a facturé, même si vous modifiez le code ultérieurement.",
            id: "Ya. Buat setiap tingkat di bawah Kode Pajak Pajak Pajak, lalu tetapkan kode untuk setiap produk atau layanan. Sebuah penjualan dapat mencampur tingkat, dan setiap kode mengatakan apakah harganya termasuk pajak atau pajak ditambahkan di atas. Perusahaan default mencakup item tanpa kode. Pajak tanda terima dengan kode dan menjaga snapshot yang dibebankan, bahkan jika Anda kemudian mengedit kode.",
            vi: "Có. Tạo từng mức thuế trong Thuế → Mã thuế, rồi gán mã cho từng sản phẩm hoặc dịch vụ. Một đơn có thể trộn nhiều mức, và mỗi mã cho biết giá đã gồm thuế hay thuế được cộng thêm. Mức mặc định của công ty áp cho mục chưa có mã. Biên lai nhóm thuế theo mã và giữ bản sao lưu đã tính, kể cả khi bạn sửa mã sau này."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Tax Codes", vi: "Mở Mã thuế" }, path: "company_tax_codes_path" }
          ]
        }
      ]
    }
  ]
}
