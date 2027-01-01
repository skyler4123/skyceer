export default {
  key: "inventory_stock",
  icon: "warehouse",
  title: {
    en: "Inventory & stock",
    vi: "Tồn kho & kho",
    es: "Inventario y existencias",
    fr: "Inventaire et stocks",
    id: "Inventaris & stok"
  },
  questions: [
    {
      slug: "on-hand-reserved-available",
      question: {
        en: "What do on hand, reserved, and available mean?",
        vi: "Tồn thực, đã giữ và khả dụng có ý nghĩa gì?",
        es: "¿Qué significa disponible, reservado y disponible?",
        fr: "Que signifie en main, réservée et disponible?",
        id: "Apa yang di tangan, dilindungi, dan ada artinya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "On hand is the physical quantity recorded for one product in one warehouse. Reserved is the quantity already promised to an unpaid order or an active event hold. Available is on hand minus reserved, never shown below zero. Sales and transfers can only use available quantity, so a product can show stock and still refuse to sell if the rest is reserved. A stock row is always per warehouse and product; there is no single company-wide on-hand number.",
            vi: "Tồn thực là số lượng vật lý được ghi cho một sản phẩm trong một kho. Đã giữ là số lượng đã hứa cho một đơn chưa thanh toán hoặc một lượt giữ chỗ đang hoạt động. Khả dụng là tồn thực trừ đã giữ, không bao giờ hiển thị dưới 0. Bán hàng và chuyển kho chỉ dùng được phần khả dụng, nên sản phẩm có thể còn tồn nhưng vẫn từ chối bán nếu phần còn lại đang bị giữ. Dòng tồn luôn theo từng kho và sản phẩm; không có một con số tồn chung toàn công ty.",
            es: "Disponible es la cantidad física registrada para un producto en un almacén. Reservada es la cantidad ya prometida para un pedido impago o un evento activo retenido. Disponible está disponible menos reservado, nunca se muestra por debajo de cero. Las ventas y transferencias sólo pueden utilizar la cantidad disponible, por lo que un producto puede mostrar stock y aun así negarse a venderse si el resto está reservado. Una fila de stock siempre es por almacén y producto; No existe un número único disponible para toda la empresa.",
            fr: "Il s'agit de la quantité physique enregistrée pour un produit dans un entrepôt. Réservé est la quantité déjà promise à une commande impayée ou une tenue d'événement actif. Disponible est à portée de main moins réservé, jamais montré en dessous de zéro. Les ventes et transferts peuvent uniquement utiliser la quantité disponible, de sorte qu'un produit peut montrer le stock et toujours refuser de vendre si le reste est réservé. Une rangée de stocks est toujours par entrepôt et par produit; il n'y a pas de numéro à la main pour toute l'entreprise.",
            id: "Di tangan ada catatan fisik untuk satu produk di satu gudang. Dicadangkan adalah kuantitas yang telah dijanjikan untuk urutan yang belum dibayar atau acara aktif. Tersedia di tangan minus reserved, tidak pernah ditampilkan di bawah nol. Penjualan dan transfer hanya dapat menggunakan kuantitas yang tersedia, sehingga produk dapat menunjukkan stok dan masih menolak untuk menjual jika sisanya dipesan. Baris saham selalu per gudang dan produk; tidak ada perusahaan tunggal-lebar on- nomor tangan."
          }
        }
      ]
    },
    {
      slug: "stock-per-warehouse",
      question: {
        en: "Why is stock tracked per warehouse instead of per branch?",
        vi: "Vì sao tồn kho theo từng kho thay vì theo chi nhánh?",
        es: "¿Por qué el seguimiento del stock se realiza por almacén y no por sucursal?",
        fr: "Pourquoi les stocks sont-ils suivis par entrepôt au lieu d'une succursale?",
        id: "Mengapa saham dilacak per gudang bukannya per cabang?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A branch is where you sell; a warehouse is where goods physically sit. One branch can be served by several warehouses, and one warehouse can serve several branches, so a single branch-level quantity would be ambiguous. Keeping stock per warehouse lets every import, export, transfer, adjustment, and count name a real source and destination. The branch sees availability through the stock chosen for selling, but the ledger stays in the warehouse.",
            vi: "Chi nhánh là nơi bạn bán; kho là nơi hàng thực sự nằm. Một chi nhánh có thể được phục vụ bởi nhiều kho, và một kho có thể phục vụ nhiều chi nhánh, nên một con số tồn theo chi nhánh sẽ mơ hồ. Giữ tồn theo kho cho phép mọi phiếu nhập, xuất, chuyển, điều chỉnh và kiểm kê nêu rõ nguồn và đích thật. Chi nhánh thấy lượng khả dụng qua nguồn tồn được chọn để bán, nhưng sổ kho vẫn nằm ở kho.",
            es: "Una sucursal es donde vendes; un almacén es el lugar donde se encuentran físicamente las mercancías. Una sucursal puede ser atendida por varios almacenes y un almacén puede servir a varias sucursales, por lo que una única cantidad a nivel de sucursal sería ambigua. Mantener stock por almacén permite que cada importación, exportación, transferencia, ajuste y recuento nombre un origen y destino real. La sucursal ve la disponibilidad a través del stock elegido para la venta, pero el libro mayor permanece en el almacén.",
            fr: "Une succursale est l'endroit où vous vendez; un entrepôt est l'endroit où les marchandises s'assoient physiquement. Une succursale peut être desservie par plusieurs entrepôts, et un entrepôt peut desservir plusieurs succursales, de sorte qu'une seule quantité de succursales serait ambiguë. La conservation des stocks par entrepôt permet à chaque importation, exportation, transfert, ajustement et comptage de nommer une source et une destination réelles. La succursale voit la disponibilité à travers le stock choisi pour la vente, mais le grand livre reste dans l'entrepôt.",
            id: "Sebuah cabang adalah tempat Anda menjual, sebuah gudang adalah di mana barang secara fisik duduk. Satu cabang dapat disajikan oleh beberapa gudang, dan satu gudang dapat melayani beberapa cabang, sehingga cabang-tingkat tunggal jumlah akan ambigu. Menjaga saham per gudang memungkinkan setiap impor, ekspor, transfer, penyesuaian, dan jumlah nama sumber nyata dan tujuan. Cabang melihat ketersediaan melalui saham yang dipilih untuk dijual, tapi buku besar tetap di gudang."
          }
        }
      ]
    },
    {
      slug: "receive-stock",
      question: {
        en: "How do I receive stock?",
        vi: "Làm sao nhập kho?",
        es: "¿Cómo recibo acciones?",
        fr: "Comment puis-je recevoir des actions?",
        id: "Bagaimana aku bisa menerima saham?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Receiving stock creates a Stock Import and an add row in the warehouse ledger; it does not edit the quantity directly. Open the Inventory console for the warehouse, choose Receive, search for the item, enter the quantity, and optionally choose the supplier and put-away location. Posting the receipt raises on hand immediately and the document appears under Inbound.",
            vi: "Nhập kho tạo một phiếu nhập (Stock Import) và một dòng add trong sổ kho của kho; hệ thống không sửa trực tiếp số lượng. Mở màn hình Inventory của kho, chọn Receive, tìm mặt hàng, nhập số lượng, rồi chọn nhà cung cấp và vị trí lưu hàng nếu có. Khi ghi nhận phiếu, tồn thực tăng ngay và phiếu xuất hiện trong mục Inbound.",
            es: "La recepción de stock crea una importación de stock y una fila de adición en el libro mayor del almacén; no edita la cantidad directamente. Abra la consola de Inventario del almacén, elija Recibir, busque el artículo, ingrese la cantidad y, opcionalmente, elija el proveedor y la ubicación de almacenamiento. La publicación del recibo aparece inmediatamente y el documento aparece en Entrante.",
            fr: "Le stock de réception crée une importation de stock et une ligne d'ajout dans le registre de l'entrepôt; il ne modifie pas directement la quantité. Ouvrez la console d'inventaire pour l'entrepôt, choisissez Recevoir, recherchez l'article, saisissez la quantité et choisissez en option l'emplacement du fournisseur et du put-away. L'affichage du reçu est immédiatement levé et le document apparaît sous la rubrique Entrée.",
            id: "Menerima saham menciptakan Impor Saham dan baris tambahan dalam buku besar gudang; itu tidak menyunting kuantitas secara langsung. Buka konsol Inventaris untuk gudang, pilih Receive, cari item, masukkan kuantitas, dan pilih pemasok dan jauhkan lokasi. Posting tanda terima di tangan segera dan dokumen muncul di bawah Inbound."
          }
        },
        {
          type: "steps",
          items: [
            { en: "Open Operations → Inventory for the warehouse.", vi: "Mở Operations → Inventory cho kho." },
            { en: "Select Receive and search for the item.", vi: "Chọn Receive và tìm mặt hàng." },
            { en: "Enter the quantity, supplier, location, and note.", vi: "Nhập số lượng, nhà cung cấp, vị trí và ghi chú." },
            { en: "Select Post receipt.", vi: "Chọn Post receipt." }
          ]
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Operations", vi: "Mở Vận hành" }, path: "company_operations_path" }
          ]
        }
      ]
    },
    {
      slug: "transfer-and-export",
      question: {
        en: "How do I transfer stock, or export it out of the company?",
        vi: "Làm sao chuyển kho hoặc xuất kho ra khỏi công ty?",
        es: "¿Cómo transfiero acciones o las exporto fuera de la empresa?",
        fr: "Comment puis-je transférer des actions ou les exporter hors de l'entreprise?",
        id: "Bagaimana saya mentransfer saham, atau mengekspornya dari perusahaan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Transfer out in the Inventory console and choose a mode. Another warehouse asks for the destination and starts a two-phase transfer: the source available quantity drops immediately as a hold, and the destination on hand rises only when someone marks it received. Leaving the company asks for a reference note and records an export, which removes the goods from the source ledger. Both modes create a document you can find under Outbound.",
            vi: "Mở Transfer out trong màn hình Inventory và chọn chế độ. Chuyển sang kho khác cần kho đích và bắt đầu luồng hai bước: lượng khả dụng ở nguồn giảm ngay như một khoản giữ, còn tồn thực ở đích chỉ tăng khi có người đánh dấu đã nhận. Xuất ra khỏi công ty cần ghi chú tham chiếu và tạo phiếu xuất, đưa hàng ra khỏi sổ kho nguồn. Cả hai chế độ đều tạo chứng từ trong mục Outbound.",
            es: "Abra Transferir en la consola de Inventario y elija un modo. Otro almacén solicita el destino e inicia una transferencia de dos fases: la cantidad disponible en origen cae inmediatamente como reserva y el destino disponible aumenta solo cuando alguien lo marca como recibido. Al salir de la empresa se solicita una nota de referencia y se registra una exportación, lo que elimina los bienes del libro mayor de origen. Ambos modos crean un documento que puede encontrar en Saliente.",
            fr: "Ouvrez Transférer dans la console Inventory et choisissez un mode. Un autre entrepôt demande la destination et commence un transfert en deux phases : la quantité disponible de la source tombe immédiatement en cale, et la destination en main ne monte que lorsque quelqu'un la marque. Quitter l'entreprise demande une note de référence et enregistre une exportation, ce qui enlève les marchandises du registre source. Les deux modes créent un document que vous pouvez trouver sous Outbound.",
            id: "Buka Transfer keluar dalam konsol Inventaris dan pilih sebuah mode. Gudang lain meminta tujuan dan memulai transfer dua tahap: sumber penurunan kuantitas segera sebagai pegangan, dan tujuan di tangan naik hanya ketika seseorang menandai diterima. Meninggalkan perusahaan meminta catatan referensi dan merekam ekspor, yang menghapus barang dari buku besar sumber. Kedua mode membuat dokumen yang dapat Anda temukan di bawah Outbound."
          }
        }
      ]
    },
    {
      slug: "adjust-stock",
      question: {
        en: "How do I correct stock with a reason?",
        vi: "Làm sao điều chỉnh tồn với lý do?",
        es: "¿Cómo corrijo el stock con un motivo?",
        fr: "Comment puis-je corriger le stock avec une raison?",
        id: "Bagaimana cara mengoreksi saham dengan alasan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use Adjust on a stock row, enter the new on-hand number, and choose a reason: Count correction, Damage, Found, or Other. Add a note when the reason needs context. The app sets on hand to the new number, leaves reserved untouched, and blocks a value below the reserved quantity with a named error. The adjustment is stored as a document, so the correction has an audit trail instead of silently changing a number.",
            vi: "Dùng Adjust trên một dòng tồn, nhập số tồn thực mới và chọn lý do: Điều chỉnh kiểm kê, Hư hỏng, Tìm thấy hoặc Khác. Thêm ghi chú khi lý do cần ngữ cảnh. Ứng dụng đặt tồn thực thành số mới, giữ nguyên phần đã giữ, và chặn giá trị thấp hơn số đã giữ bằng lỗi nêu rõ. Điều chỉnh được lưu thành chứng từ, nên lần sửa có nhật ký thay vì âm thầm đổi số.",
            es: "Utilice Ajustar en una fila de acciones, ingrese el nuevo número disponible y elija un motivo: Corrección de conteo, Daño, Encontrado u Otro. Agregue una nota cuando el motivo necesite contexto. La aplicación se pone a disposición del nuevo número, deja lo reservado intacto y bloquea un valor por debajo de la cantidad reservada con un error denominado. El ajuste se almacena como un documento, por lo que la corrección tiene un seguimiento de auditoría en lugar de cambiar silenciosamente un número.",
            fr: "Utilisez Ajuster sur une ligne de stock, entrez le nouveau numéro de main et choisissez une raison : Correction du nombre, Dommages, Trouvés ou Autre. Ajoutez une note lorsque la raison nécessite un contexte. L'application se range sur le nouveau numéro, laisse laissé intact, et bloque une valeur en dessous de la quantité réservée avec une erreur nommée. Le rajustement est stocké comme document, de sorte que la correction a une piste de vérification au lieu de changer silencieusement un nombre.",
            id: "Gunakan Sesuaikan pada baris stok, masukkan nomor on-hand baru, dan pilih alasan: koreksi hitungan, Kerusakan, Ditemukan, atau Lainnya. Tambahkan catatan ketika alasan membutuhkan konteks. Aplikasi ini mengatur dengan tangan ke nomor baru, daun disimpan tidak tersentuh, dan memblokir nilai di bawah jumlah cadangan dengan kesalahan bernama. Penyesuaian disimpan sebagai dokumen, sehingga koreksi memiliki jejak audit daripada diam-diam mengubah nomor."
          }
        }
      ]
    },
    {
      slug: "reorder-point",
      question: {
        en: "What is the reorder point, and what does Reorder create?",
        vi: "Điểm đặt hàng lại là gì và nút Reorder tạo ra gì?",
        es: "¿Qué es el punto de reorden y qué crea Reorder?",
        fr: "Qu'est-ce que le point de réordre, et que crée Reorder?",
        id: "Apa titik reorder, dan apa yang Reorder buat?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The reorder point is the level where a row becomes Low: an active ReorderRule's minimum plus safety stock, or the company default of 10 when no rule exists. Reorder appears on Low and Out rows. It creates or reuses one open purchase draft for that product and warehouse, with the shortfall as the default quantity, and approval/receipt continue on the purchase screens. Pressing the action again opens the same draft instead of creating duplicates.",
            vi: "Điểm đặt hàng lại là ngưỡng mà dòng tồn trở thành Thấp: mức tối thiểu của ReorderRule đang hoạt động cộng tồn an toàn, hoặc mặc định công ty là 10 khi chưa có quy tắc. Nút Reorder xuất hiện trên dòng Thấp và Hết. Nó tạo hoặc dùng lại một đơn mua nháp đang mở cho sản phẩm và kho đó, với số lượng mặc định là phần thiếu; việc duyệt và nhận hàng tiếp tục trên màn hình mua hàng. Bấm lại sẽ mở đúng đơn nháp đó thay vì tạo trùng.",
            es: "El punto de reorden es el nivel en el que una fila se vuelve Baja: el mínimo activo de una ReorderRule más el stock de seguridad, o el valor predeterminado de 10 de la empresa cuando no existe ninguna regla. Reordenar aparece en las filas Bajo y Fuera. Crea o reutiliza un borrador de compra abierto para ese producto y almacén, con el déficit como cantidad predeterminada y la aprobación/recibo continúa en las pantallas de compra. Al presionar la acción nuevamente se abre el mismo borrador en lugar de crear duplicados.",
            fr: "Le point de réordre est le niveau où une ligne devient Low : un minimum de ReorderRule actif plus le stock de sécurité, ou le défaut de l'entreprise de 10 quand aucune règle n'existe. La réorganisation apparaît sur les lignes Low et Out. Il crée ou réutilise une ébauche d'achat ouverte pour ce produit et cet entrepôt, le manque à gagner étant la quantité par défaut, et l'approbation/reçu continue sur les écrans d'achat. La pression sur l'action ouvre de nouveau le même projet au lieu de créer des duplicatas.",
            id: "Titik reorder adalah tingkat di mana baris menjadi Rendah: sebuah ReorderRule yang aktif minimal ditambah saham keamanan, atau baku dari 10 ketika tidak ada aturan yang ada. Reorder muncul pada baris Low and Out. Ini menciptakan atau menggunakan kembali satu rancangan pembelian terbuka untuk produk itu dan gudang, dengan kekurangan sebagai jumlah baku, dan persetujuan / tanda terima terus pada layar pembelian. Menekan tindakan lagi membuka rancangan yang sama daripada membuat duplikat."
          }
        }
      ]
    },
    {
      slug: "cycle-count",
      question: {
        en: "How does a cycle count work, and what happens to variance?",
        vi: "Kiểm kê hoạt động thế nào và chênh lệch được xử lý ra sao?",
        es: "¿Cómo funciona un recuento cíclico y qué sucede con la varianza?",
        fr: "Comment fonctionne le calcul d'un cycle, et qu'arrive - t - il à la variation?",
        id: "Bagaimana siklus menghitung bekerja, dan apa yang terjadi pada perbedaan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Start a count from the Inventory console; only one count can be open per warehouse. The sheet shows the expected on hand for each row and lets you enter the counted quantity, with a live variance. Save progress keeps the session across a refresh. Submit posts one adjustment per line whose counted number differs, with reason Count; a zero-variance submit still records that the count happened, and any row that would fall below reserved is skipped with a named error.",
            vi: "Bắt đầu kiểm kê từ màn hình Inventory; mỗi kho chỉ có một phiên kiểm kê mở. Bảng hiện tồn thực dự kiến của từng dòng và cho nhập số đếm thực tế, kèm chênh lệch trực tiếp. Lưu tiến độ giữ phiên qua lần tải lại. Gửi sẽ tạo một điều chỉnh cho mỗi dòng có số đếm khác, với lý do Kiểm kê; phiên không chênh lệch vẫn ghi nhận đã kiểm kê, và dòng nào sẽ xuống dưới mức đã giữ sẽ bị bỏ qua kèm lỗi nêu rõ.",
            es: "Inicie un recuento desde la consola de Inventario; Sólo se puede abrir un conteo por almacén. La hoja muestra la cantidad disponible esperada para cada fila y le permite ingresar la cantidad contada, con una variación en vivo. El progreso de guardado mantiene la sesión actualizada. Enviar publicaciones un ajuste por línea cuyo número contado difiere, con el motivo Contar; un envío de variación cero aún registra que ocurrió el recuento, y cualquier fila que caiga por debajo de reservada se omite con un error con nombre.",
            fr: "Démarrez un compte depuis la console d'inventaire; un seul compte peut être ouvert par entrepôt. La feuille indique la quantité attendue pour chaque ligne et vous permet d'entrer la quantité comptée, avec une variance en direct. Enregistrer les progrès maintient la session à travers un rafraîchissement. Soumettre affiche un ajustement par ligne dont le nombre compte diffère, avec la raison Count; une variable zéro soumettre toujours les enregistrements que le décompte s'est produit, et toute ligne qui tomberait sous réservée est sautée avec une erreur nommée.",
            id: "Mulai menghitung dari konsol Inventaris; hanya satu jumlah dapat dibuka setiap gudang. Lembar ini menunjukkan yang diharapkan di tangan untuk setiap baris dan memungkinkan Anda memasukkan jumlah dihitung, dengan variasi hidup. Simpan kemajuan menjaga sesi di penyegaran. Kirim postingan satu penyesuaian per baris yang dihitung nomor berbeda, dengan alasan Count; sebuah pengiriman z-varient masih catatan bahwa jumlah yang terjadi, dan baris yang akan jatuh di bawah reserved adalah dilewati dengan kesalahan bernama."
          }
        }
      ]
    },
    {
      slug: "stock-statuses",
      question: {
        en: "What do In stock, Low, and Out mean?",
        vi: "Trạng thái Còn hàng, Thấp và Hết có ý nghĩa gì?",
        es: "¿Qué significa En stock, Bajo y Agotado?",
        fr: "Que signifie En stock, Low et Out?",
        id: "Apa arti saham?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Out means available is zero or below. Low means available is at or below the row's reorder point. In stock means available is above the reorder point. The status uses available, not on hand, so a row with stock but many reservations can still be Low or Out. The filter counts use the same threshold expression as the rows, so the tab number and the visible rows agree.",
            vi: "Hết nghĩa là khả dụng bằng 0 hoặc thấp hơn. Thấp nghĩa là khả dụng bằng hoặc dưới điểm đặt hàng lại của dòng. Còn hàng nghĩa là khả dụng trên điểm đặt hàng lại. Trạng thái dùng khả dụng, không phải tồn thực, nên dòng còn hàng nhưng bị giữ nhiều vẫn có thể Thấp hoặc Hết. Số đếm trên bộ lọc dùng cùng biểu thức ngưỡng với các dòng, nên số trên tab và các dòng hiển thị khớp nhau.",
            es: "Out significa que disponible es cero o inferior. Bajo significa que disponible está en o por debajo del punto de reorden de la fila. En existencia significa que disponible está por encima del punto de reorden. El estado utiliza disponible, no disponible, por lo que una fila con stock pero muchas reservas aún pueden estar bajas o agotadas. Los recuentos de filtros utilizan la misma expresión de umbral que las filas, por lo que el número de pestaña y las filas visibles coinciden.",
            fr: "Les moyens disponibles sont nuls ou inférieurs. Faibles moyens disponibles est à ou en dessous du point de réordre de la ligne. En stock, les moyens disponibles sont au-dessus du point de réorganisation. L'état utilise disponibles, non pas à portée de main, donc une rangée avec stock mais de nombreuses réservations peuvent encore être Low ou Out. Le nombre de filtres utilise la même expression de seuil que les lignes, de sorte que le numéro d'onglet et les lignes visibles sont d'accord.",
            id: "Keluar berarti tersedia adalah nol atau di bawah. Low berarti tersedia di atau di bawah titik reorder baris ini. Dalam stok berarti tersedia di atas titik reorder. Status menggunakan tersedia, tidak di tangan, sehingga baris dengan saham tetapi banyak pemesanan masih dapat Low atau Out. Filter berarti menggunakan ekspresi threshold yang sama dengan baris, sehingga nomor tab dan baris yang terlihat setuju."
          }
        }
      ]
    },
    {
      slug: "delete-stock-with-reservations",
      question: {
        en: "Why can’t I delete a stock row that has reservations?",
        vi: "Vì sao không thể xóa dòng tồn đang có lượng giữ?",
        es: "¿Por qué no puedo eliminar una fila de stock que tiene reservas?",
        fr: "Pourquoi puis-je supprimer une ligne de stock qui a des réservations ?",
        id: "Mengapa saya tidak bisa menghapus baris saham yang memiliki pemesanan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A stock row with pending reservations is referenced by an unpaid order or an active event hold; deleting it would leave that commitment without a source. The app therefore blocks the delete while pendings exist. Release or complete the related orders/events, or adjust the row only after the reservations clear. If the row is simply no longer used, set it inactive or archive it instead of deleting it.",
            vi: "Dòng tồn đang có lượng giữ được tham chiếu bởi một đơn chưa thanh toán hoặc một lượt giữ chỗ đang hoạt động; xóa đi sẽ để cam kết đó không còn nguồn. Vì vậy ứng dụng chặn xóa khi còn lượng giữ. Hãy giải phóng hoặc hoàn tất đơn/sự kiện liên quan, hoặc chỉ điều chỉnh dòng sau khi hết lượng giữ. Nếu dòng không còn dùng, hãy đặt ngừng hoạt động hoặc lưu trữ thay vì xóa.",
            es: "Una fila de acciones con reservas pendientes está referenciada por una orden impaga o una retención de evento activa; eliminarlo dejaría ese compromiso sin una fuente. Por lo tanto, la aplicación bloquea la eliminación mientras existan pendientes. Libere o complete los pedidos/eventos relacionados, o ajuste la fila solo después de que se borre las reservas. Si la fila simplemente ya no se usa, configúrela como inactiva o archívela en lugar de eliminarla.",
            fr: "Une rangée d'actions avec réserves en attente est référencée par une commande impayée ou une tenue d'événements actifs; la suppression de cette ligne laisserait cet engagement sans source. L'application bloque donc la suppression pendant que les en attente existent. Relâchez ou remplissez les commandes/événements connexes, ou ajustez la ligne seulement après que les réservations soient claires. Si la ligne n'est tout simplement plus utilisée, définissez-la inactive ou archivez-la au lieu de la supprimer.",
            id: "Baris stok dengan pemesanan tertunda direferensikan dengan urutan yang belum dibayar atau urutan acara aktif; menghapusnya akan meninggalkan komitmen tanpa sumber. Aplikasinya menghalangi penghapusan saat pening ada. Release atau menyelesaikan yang terkait perintah / acara, atau menyesuaikan baris hanya setelah pemesanan jelas. Jika baris tidak lagi digunakan, set tidak aktif atau arsip itu bukan menghapusnya."
          }
        }
      ]
    },
    {
      slug: "inventory-not-built",
      status: "planned",
      question: {
        en: "Why are BOM, zones, pallets, and RFID not available?",
        vi: "Vì sao chưa có BOM, khu vực, pallet và RFID?",
        es: "¿Por qué no están disponibles las listas de materiales, zonas, palés y RFID?",
        fr: "Pourquoi BOM, zones, palettes et RFID ne sont pas disponibles?",
        id: "Mengapa BOM, zona, palet, dan RFID tidak tersedia?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The app deliberately models stock as quantity per product per warehouse, with a ledger-driven movement path. Bills of material, zone utilization, pallets, cartons, dock doors, and RFID would each add a different capacity or tracking model that the current inventory domain does not have. Rather than show invented percentages or fake rack numbers, the Inventory console shows only real rows, locations, and documents. These capabilities are tracked in the backlog and would be a separate inventory expansion, not a cosmetic toggle.",
            vi: "Ứng dụng cố ý mô hình hóa tồn kho là số lượng theo sản phẩm và kho, với đường biến động dựa trên sổ kho. Định mức nguyên vật liệu (BOM), tỷ lệ sử dụng khu vực, pallet, thùng, cửa bốc xếp và RFID đều cần một mô hình công suất hoặc theo dõi khác mà miền tồn kho hiện tại chưa có. Thay vì hiện phần trăm bịa hoặc số kệ giả, màn hình Inventory chỉ hiện dòng, vị trí và chứng từ thật. Các khả năng này đang được ghi trong backlog và sẽ là một mở rộng tồn kho riêng, không phải một nút bật/tắt.",
            es: "La aplicación modela deliberadamente el stock como cantidad por producto por almacén, con una ruta de movimiento basada en el libro mayor. Las listas de materiales, la utilización de zonas, los palés, las cajas de cartón, las puertas de los muelles y la RFID agregarían cada uno una capacidad diferente o un modelo de seguimiento que el dominio de inventario actual no tiene. En lugar de mostrar porcentajes inventados o números de bastidor falsos, la consola de Inventario muestra sólo filas, ubicaciones y documentos reales. Estas capacidades se rastrean en el trabajo pendiente y serían una expansión de inventario separada, no un cambio cosmético.",
            fr: "L'application modélise délibérément le stock comme quantité par produit par entrepôt, avec un chemin de mouvement du grand livre. Des connaissements de matériel, d'utilisation de la zone, de palettes, de cartons, de portes à quai et de RFID ajouteraient chacun une capacité ou un modèle de suivi différent que le domaine d'inventaire actuel ne possède pas. Plutôt que de montrer des pourcentages inventés ou de faux numéros de rack, la console Inventory ne montre que des lignes, des emplacements et des documents réels. Ces capacités sont suivies dans l'arriéré et constitueraient une expansion distincte de l'inventaire, et non une bascule cosmétique.",
            id: "Aplikasi sengaja saham model sebagai kuantitas per produk per gudang, dengan ledger- jalur gerakan didorong. Bills bahan, pemanfaatan zona, palet, karton, pintu dermaga, dan RFID akan menambah kapasitas yang berbeda atau model pelacakan bahwa domain inventaris saat ini tidak memiliki. Daripada menunjukkan persentase yang ditemukan atau nomor rak palsu, konsol Inventaris hanya menunjukkan baris asli, lokasi, dan dokumen. Kemampuan-kemampuan ini dilacak di backlog dan akan menjadi terpisah inventaris ekspansi, bukan toggle kosmetik."
          }
        }
      ]
    }
  ]
}
