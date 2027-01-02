export default {
  key: "customization_payment_methods",
  icon: "tune",
  title: {
    en: "Customization & payment methods",
    es: "Personalización y métodos de pago",
    fr: "Personnalisation & méthodes de paiement",
    id: "Metode pelanggan & pembayaran",
    vi: "Tùy chỉnh & phương thức thanh toán"
  },
  questions: [
    {
      slug: "categories-properties-tables",
      question: {
        en: "How do categories, dynamic properties, and dynamic tables work together?",
        es: "¿Cómo funcionan juntas las categorías, las propiedades dinámicas y las tablas dinámicas?",
        fr: "Comment les catégories, les propriétés dynamiques et les tables dynamiques fonctionnent-elles ensemble?",
        id: "Bagaimana kategori, sifat dinamis, dan tabel dinamis bekerja sama?",
        vi: "Danh mục, thuộc tính động và bảng động phối hợp thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "One category owns three related pieces: the record's classification, its property mapping (what the extra fields mean), and its table configuration (which columns and filters the list shows). A record is created under a category, so its fields and list layout follow that category. The index opens on the first category for the resource unless you switch, which is why the first category should have data. These three pieces are edited on Categories, Dynamic Properties, and Dynamic Tables, not on the record form.",
            es: "Una categoría posee tres piezas relacionadas: la clasificación del registro, su asignación de propiedades (qué significan los campos adicionales) y su configuración de tabla (qué columnas y filtros muestra la lista). Un registro se crea bajo una categoría, por lo que sus campos y el diseño de la lista siguen esa categoría. El índice se abre en la primera categoría del recurso a menos que cambie, razón por la cual la primera categoría debe tener datos. Estas tres piezas se editan en Categorías, Propiedades dinámicas y Tablas dinámicas, no en el formulario de registro.",
            fr: "Une catégorie possède trois éléments connexes : la classification de l'enregistrement, sa cartographie des propriétés (ce que signifient les champs supplémentaires) et sa configuration de tableau (qui affiche les colonnes et les filtres de la liste). Un enregistrement est créé sous une catégorie, de sorte que ses champs et la mise en page de la liste suivent cette catégorie. L'index s'ouvre sur la première catégorie de la ressource sauf si vous changez, c'est pourquoi la première catégorie devrait avoir des données. Ces trois pièces sont éditées sur Catégories, Propriétés Dynamiques et Tableaux Dynamiques, pas sur le formulaire d'enregistrement.",
            id: "Satu kategori memiliki tiga bagian terkait: klasifikasi rekaman, pemetaan properti (apa arti bidang ekstra), dan konfigurasi tabel (kolom dan penyaring daftar acara). Sebuah catatan dibuat di bawah kategori, sehingga bidang dan daftar tata letak mengikuti kategori itu. Indeks terbuka pada kategori pertama untuk sumber daya kecuali Anda beralih, itulah sebabnya kategori pertama harus memiliki data. Ketiga potongan ini diedit pada Kategori, Properti Dinamis, dan Tabel Dinamis, tidak pada bentuk rekaman.",
            vi: "Một danh mục sở hữu ba phần liên quan: phân loại bản ghi, ánh xạ thuộc tính (trường phụ có ý nghĩa gì) và cấu hình bảng (cột và bộ lọc danh sách hiển thị). Bản ghi được tạo dưới một danh mục, nên trường và bố cục danh sách theo danh mục đó. Danh sách mở ở danh mục đầu tiên của tài nguyên trừ khi bạn chuyển, vì vậy danh mục đầu tiên nên có dữ liệu. Ba phần này được sửa ở Danh mục, Thuộc tính động và Bảng động, không phải trên biểu mẫu bản ghi."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Categories", vi: "Mở Danh mục" }, path: "company_categories_path" },
            { label: { en: "Open Dynamic Properties", vi: "Mở Thuộc tính động" }, path: "company_property_mappings_path" },
            { label: { en: "Open Dynamic Tables", vi: "Mở Bảng động" }, path: "company_table_configs_path" }
          ]
        }
      ]
    },
    {
      slug: "property-types-and-slots",
      question: {
        en: "What field types can I add, and how many?",
        es: "¿Qué tipos de campos puedo agregar y cuántos?",
        fr: "Quels types de champs puis-je ajouter et combien?",
        id: "Apa jenis lapangan yang bisa saya tambahkan, dan berapa banyak?",
        vi: "Có thể thêm những loại trường nào và bao nhiêu?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "You can map five types: text, whole number, decimal (up to four decimal places), yes/no, and date and time. The app assigns the field automatically; you choose the label and type, not a column name. The available fields per type are finite and shared by the resource, so a category can only use the fields that exist. Blank values are allowed, and the type rule is enforced on save; custom validation rules are not supported.",
            es: "Puede asignar cinco tipos: texto, número entero, decimal (hasta cuatro decimales), sí/no y fecha y hora. La aplicación asigna el campo automáticamente; usted elige la etiqueta y el tipo, no el nombre de una columna. Los campos disponibles por tipo son finitos y compartidos por el recurso, por lo que una categoría sólo puede utilizar los campos que existen. Se permiten valores en blanco y la regla de tipo se aplica al guardar; No se admiten reglas de validación personalizadas.",
            fr: "Vous pouvez cartographier cinq types : texte, nombre entier, décimale (jusqu'à quatre décimales), oui/non, et date et heure. L'application assigne automatiquement le champ ; vous choisissez l'étiquette et tapez, et non un nom de colonne. Les champs disponibles par type sont finis et partagés par la ressource, donc une catégorie ne peut utiliser que les champs existants. Les valeurs vides sont autorisées et la règle de type est appliquée lors de l'enregistrement; les règles de validation personnalisées ne sont pas prises en charge.",
            id: "Anda dapat memetakan lima jenis: teks, seluruh nomor, desimal (hingga empat tempat desimal), ya / tidak, dan tanggal dan waktu. Aplikasi ini menunjuk ruas secara otomatis; Anda memilih label dan ketik, bukan nama kolom. Ruas yang tersedia per tipe terbatas dan dibagikan oleh sumber daya, sehingga kategori hanya dapat menggunakan bidang yang ada. Nilai kosong diijinkan, dan aturan tipe dijalankan pada menyimpan; aturan validasi gubahan tidak didukung.",
            vi: "Bạn có thể ánh xạ năm loại: văn bản, số nguyên, số thập phân (tối đa bốn chữ số thập phân), có/không, và ngày giờ. Ứng dụng tự gán trường; bạn chọn nhãn và kiểu, không chọn tên cột. Số trường khả dụng theo từng kiểu có giới hạn và dùng chung cho tài nguyên, nên một danh mục chỉ dùng được các trường đang có. Giá trị trống được phép, quy tắc kiểu được kiểm tra khi lưu; không hỗ trợ quy tắc kiểm tra tùy chỉnh."
          }
        }
      ]
    },
    {
      slug: "sensitive-personal-data-fields",
      question: {
        en: "How do I store sensitive personal data in a custom field safely?",
        es: "¿Cómo almaceno datos personales confidenciales en un campo personalizado de forma segura?",
        fr: "Comment puis-je stocker des données personnelles sensibles dans un champ personnalisé en toute sécurité?",
        id: "Bagaimana cara menyimpan data pribadi yang sensitif dalam bidang kustom dengan aman?",
        vi: "Làm sao lưu dữ liệu cá nhân nhạy cảm trong trường tùy chỉnh an toàn?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Dynamic Properties, open the field's Configure panel, and label it under Personal data: choose Sensitive personal data for bank details, health information, identity numbers, or salary, and add a short Purpose such as Payroll payout. Choose Personal data (basic) for contact details and Not personal data (the default) for fields like shoe size. Save with Save Changes. Fields you leave unlabelled are treated as not personal data, so they show and search normally — label a field sensitive before putting bank, health, ID or salary data in it.",
            es: "Abra Propiedades dinámicas, abra el panel Configurar del campo y etiquételo en Datos personales: elija Datos personales confidenciales para detalles bancarios, información de salud, números de identidad o salario, y agregue un Propósito breve, como pago de nómina. Elija Datos personales (básicos) para los detalles de contacto y No datos personales (valor predeterminado) para campos como la talla de zapato. Guardar con Guardar cambios. Los campos que deja sin etiquetar no se tratan como datos personales, por lo que se muestran y buscan normalmente: etiquete un campo como confidencial antes de incluir datos bancarios, de salud, de identificación o salariales.",
            fr: "Ouvrez Dynamic Properties, ouvrez le panneau Configurer du champ, et l'étiquetez sous Données personnelles : choisissez Données personnelles sensibles pour les données bancaires, les informations de santé, les numéros d'identité ou le salaire, et ajoutez un bref but comme le paiement de la paie. Choisissez les données personnelles (de base) pour les coordonnées et non les données personnelles (par défaut) pour des champs comme la taille de la chaussure. Enregistrer avec Enregistrer les modifications. Les champs que vous laissez non étiquetés sont traités comme des données non personnelles, de sorte qu'ils montrent et recherchent normalement — étiquettez un champ sensible avant de mettre des données bancaires, de santé, d'identification ou de salaire.",
            id: "Open Dynamic Properties, buka panel konfigurasi lapangan, dan beri label di bawah data Personal: pilih data pribadi Sensitif untuk rincian bank, informasi kesehatan, nomor identitas, atau gaji, dan tambahkan potongan pendek seperti pembayaran. Pilih Data Pribadi (dasar) untuk rincian kontak dan bukan data pribadi (baku) untuk ruas seperti ukuran sepatu. Simpan dengan Simpan Perubahan. Fields yang anda tinggalkan tidak diberi label dianggap sebagai bukan data pribadi, jadi mereka menunjukkan dan mencari secara normal - melabeli bidang sensitif sebelum menempatkan bank, kesehatan, ID, atau data gaji di dalamnya.",
            vi: "Mở Thuộc tính động, mở bảng Configure của trường và gắn nhãn trong mục Dữ liệu cá nhân: chọn Dữ liệu cá nhân nhạy cảm cho thông tin ngân hàng, sức khỏe, số định danh hoặc lương, và thêm Mục đích ngắn gọn như Chi lương. Chọn Dữ liệu cá nhân (cơ bản) cho thông tin liên hệ và Không phải dữ liệu cá nhân (mặc định) cho trường như cỡ giày. Lưu bằng Lưu thay đổi. Trường chưa gắn nhãn được coi là không phải dữ liệu cá nhân nên hiển thị và tìm kiếm bình thường — hãy gắn nhãn nhạy cảm trước khi đưa dữ liệu ngân hàng, sức khỏe, định danh hoặc lương vào trường."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Dynamic Properties", vi: "Mở Thuộc tính động" }, path: "company_property_mappings_path" }
          ]
        }
      ]
    },
    {
      slug: "who-sees-sensitive-values",
      question: {
        en: "Who can see sensitive field values?",
        es: "¿Quién puede ver los valores de los campos confidenciales?",
        fr: "Qui peut voir des valeurs de champ sensibles?",
        id: "Siapa yang bisa melihat nilai-nilai lapangan yang sensitif?",
        vi: "Ai có thể xem giá trị trường nhạy cảm?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Sensitive fields start hidden in dynamic tables. In employee and customer lists and details, their values show as dots for most people; the company owner, platform staff, and the person the record belongs to see the real values. People who can edit the record see the real values in the edit form, so only give edit access to people who should see them.",
            es: "Los campos confidenciales comienzan ocultos en las tablas dinámicas. En las listas y detalles de empleados y clientes, sus valores se muestran como puntos para la mayoría de las personas; el propietario de la empresa, el personal de la plataforma y la persona a la que pertenece el registro pueden ver los valores reales. Las personas que pueden editar el registro ven los valores reales en el formulario de edición, por lo que solo conceda acceso de edición a las personas que deberían verlos.",
            fr: "Les champs sensibles commencent à être cachés dans des tables dynamiques. Dans les listes et les détails des employés et des clients, leurs valeurs apparaissent comme des points pour la plupart des gens; le propriétaire de l'entreprise, le personnel de la plateforme, et la personne que l'enregistrement appartient à voir les valeurs réelles. Les personnes qui peuvent modifier l'enregistrement voient les valeurs réelles dans le formulaire d'édition, donc ne donnent accès à éditer qu'aux personnes qui devraient les voir.",
            id: "Ruas sensitif mulai disembunyikan dalam tabel dinamis. Dalam daftar karyawan dan pelanggan dan rincian, nilai-nilai mereka menunjukkan sebagai titik bagi kebanyakan orang; pemilik perusahaan, staf platform, dan orang yang catatan memiliki untuk melihat nilai-nilai nyata. Orang yang dapat mengedit rekaman dapat melihat nilai sebenarnya dalam bentuk penyuntingan, jadi hanya memberikan akses ke orang-orang yang seharusnya melihatnya.",
            vi: "Trường nhạy cảm mặc định ẩn trong bảng động. Trong danh sách và chi tiết nhân viên, khách hàng, giá trị của chúng hiển thị dưới dạng dấu chấm với hầu hết mọi người; chủ công ty, nhân viên nền tảng và chính người trong hồ sơ sẽ thấy giá trị thật. Người có quyền sửa hồ sơ sẽ thấy giá trị thật trong biểu mẫu sửa, vì vậy chỉ cấp quyền sửa cho người nên xem chúng."
          }
        }
      ]
    },
    {
      slug: "sensitive-search-export",
      question: {
        en: "Can I search, filter, or export sensitive field values?",
        es: "¿Puedo buscar, filtrar o exportar valores de campos confidenciales?",
        fr: "Puis-je rechercher, filtrer ou exporter des valeurs de champ sensibles?",
        id: "Dapatkah saya mencari, menyaring, atau mengekspor nilai lapangan sensitif?",
        vi: "Tôi có thể tìm kiếm, lọc hoặc xuất giá trị trường nhạy cảm không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Fields labelled sensitive are kept out of search and filters, so you cannot find a record by a bank account number stored in a sensitive field; search by name, code, or the standard columns instead. Fields labelled not personal data or basic — including unlabelled fields — search and filter normally. Exports skip hidden columns, and sensitive values are masked for everyone except the company owner, platform staff, and the person themselves.",
            es: "Los campos etiquetados como confidenciales se mantienen fuera de la búsqueda y los filtros, por lo que no puede encontrar un registro mediante un número de cuenta bancaria almacenado en un campo confidencial; busque por nombre, código o las columnas estándar. Los campos etiquetados como datos no personales o básicos, incluidos los campos sin etiquetar, se buscan y filtran normalmente. Las exportaciones omiten columnas ocultas y los valores confidenciales están enmascarados para todos excepto para el propietario de la empresa, el personal de la plataforma y la propia persona.",
            fr: "Les champs marqués sensibles sont gardés hors de la recherche et des filtres, de sorte que vous ne pouvez pas trouver un enregistrement par un numéro de compte bancaire stocké dans un champ sensible; recherche par nom, code, ou les colonnes standard à la place. Les champs étiquetés ne sont pas des données à caractère personnel ou de base — y compris les champs non étiquetés — recherche et filtrage normalement. Les exportations sautent les colonnes cachées, et les valeurs sensibles sont masquées pour tout le monde sauf le propriétaire de l'entreprise, le personnel de la plateforme, et la personne elle-même.",
            id: "Fields dilabeli sensitif disimpan diluar dari pencarian dan penyaring, sehingga anda tidak dapat menemukan catatan oleh nomor rekening bank disimpan dalam sebuah field sensitif; cari dengan nama, kode, atau kolom standar. Fields tidak diberi label data pribadi atau dasar - termasuk ruas tidak terlabel - pencarian dan penyaring biasanya. Exports melewatkan kolom tersembunyi, dan nilai-nilai sensitif bertopeng bagi semua orang kecuali pemilik perusahaan, staf platform, dan orang itu sendiri.",
            vi: "Trường gắn nhãn nhạy cảm bị loại khỏi tìm kiếm và bộ lọc, nên bạn không thể tìm hồ sơ bằng số tài khoản ngân hàng lưu trong trường nhạy cảm; hãy tìm theo tên, mã hoặc các cột tiêu chuẩn. Trường gắn nhãn không phải dữ liệu cá nhân hoặc cơ bản — kể cả trường chưa gắn nhãn — tìm kiếm và lọc bình thường. File xuất bỏ qua cột đang ẩn, và giá trị nhạy cảm bị che với mọi người trừ chủ công ty, nhân viên nền tảng và chính người trong hồ sơ."
          }
        }
      ]
    },
    {
      slug: "columns-order-filters",
      question: {
        en: "How do I hide, reorder, or filter columns?",
        es: "¿Cómo oculto, reordeno o filtro columnas?",
        fr: "Comment cacher, réorganiser ou filtrer des colonnes ?",
        id: "Bagaimana cara menyembunyikan, memesan ulang, atau filter kolom?",
        vi: "Làm sao ẩn, sắp xếp lại hoặc lọc cột?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Dynamic Tables, choose the category, and edit its table configuration. Each column can be visible or hidden, has an order, and can opt into search or a filter; a filter can be a range or a set of buckets for numbers and dates. The record form still shows the fields for that category, so hiding a column only changes the list, not the stored value. The first column is typically the record name and should stay visible.",
            es: "Abra Tablas dinámicas, elija la categoría y edite la configuración de su tabla. Cada columna puede estar visible u oculta, tiene un orden y puede optar por una búsqueda o un filtro; un filtro puede ser un rango o un conjunto de depósitos para números y fechas. El formulario de registro todavía muestra los campos para esa categoría, por lo que ocultar una columna solo cambia la lista, no el valor almacenado. La primera columna suele ser el nombre del registro y debe permanecer visible.",
            fr: "Ouvrez les tables dynamiques, choisissez la catégorie et modifiez sa configuration de table. Chaque colonne peut être visible ou cachée, a un ordre, et peut opter pour la recherche ou un filtre; un filtre peut être une gamme ou un ensemble de seaux pour les nombres et les dates. Le formulaire d'enregistrement affiche toujours les champs de cette catégorie, donc cacher une colonne ne change que la liste, et non la valeur stockée. La première colonne est généralement le nom de l'enregistrement et devrait rester visible.",
            id: "Buka Tabel Dinamis, pilih kategori, dan sunting konfigurasi tabel. Setiap kolom dapat terlihat atau disembunyikan, memiliki urutan, dan dapat memilih ke dalam pencarian atau filter; filter dapat berupa jangkauan atau satu set ember untuk nomor dan tanggal. Formulir rekaman masih menampilkan ruas untuk kategori itu, jadi menyembunyikan kolom hanya mengubah daftar, bukan nilai yang tersimpan. Kolom pertama biasanya nama rekaman dan harus tetap terlihat.",
            vi: "Mở Bảng động, chọn danh mục và sửa cấu hình bảng. Mỗi cột có thể hiện hoặc ẩn, có thứ tự, và có thể bật tìm kiếm hoặc bộ lọc; bộ lọc có thể là khoảng hoặc các nhóm cho số và ngày. Biểu mẫu bản ghi vẫn hiện trường của danh mục đó, nên ẩn cột chỉ đổi danh sách, không đổi giá trị đã lưu. Cột đầu thường là tên bản ghi và nên giữ hiển thị."
          }
        }
      ]
    },
    {
      slug: "table-config-logs",
      question: {
        en: "What are table config logs for?",
        es: "¿Para qué sirven los registros de configuración de tablas?",
        fr: "À quoi servent les journaux de configuration de table ?",
        id: "Untuk apa catatan konfigurasi meja?",
        vi: "Nhật ký cấu hình bảng dùng để làm gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Table Config Logs record changes to a table configuration: who changed it, when, and what changed. Use them when a column disappears, a filter behaves differently, or two administrators disagree about the layout. The log is an audit trail, not an undo button; to restore a layout, edit the table configuration back to the intended columns. Similar logs exist for attendance, event, and workflow configuration changes.",
            es: "Los registros de configuración de tabla registran los cambios en la configuración de una tabla: quién la cambió, cuándo y qué cambió. Utilícelos cuando una columna desaparezca, un filtro se comporte de manera diferente o dos administradores no estén de acuerdo con el diseño. El registro es un registro de auditoría, no un botón para deshacer; para restaurar un diseño, edite la configuración de la tabla nuevamente a las columnas deseadas. Existen registros similares para cambios de configuración de asistencia, eventos y flujo de trabajo.",
            fr: "Table Config Logs change la configuration d'une table : qui l'a modifiée, quand et ce qui a changé. Utilisez-les quand une colonne disparaît, un filtre se comporte différemment, ou deux administrateurs ne sont pas d'accord sur la mise en page. Le journal est une piste d'audit, et non un bouton de désactivation; pour restaurer une mise en page, modifiez la configuration de la table vers les colonnes prévues. Des journaux similaires existent pour les changements de configuration de la présence, de l'événement et du workflow.",
            id: "Konfigurasi Tabel Log berubah ke konfigurasi tabel: yang mengubahnya, kapan, dan apa yang berubah. Gunakan mereka ketika kolom menghilang, filter berperilaku berbeda, atau dua administrator tidak setuju tentang tata letak. Log adalah jejak audit, bukan tombol ulang; untuk mengembalikan tata letak, menyunting konfigurasi tabel kembali ke kolom yang diinginkan. log serupa ada untuk kehadiran, acara, dan perubahan konfigurasi arus kerja.",
            vi: "Nhật ký cấu hình bảng ghi lại thay đổi của một cấu hình bảng: ai đổi, khi nào và đổi gì. Dùng khi một cột biến mất, bộ lọc chạy khác hoặc hai quản trị viên không thống nhất về bố cục. Nhật ký là dấu vết kiểm tra, không phải nút hoàn tác; muốn khôi phục bố cục, hãy sửa cấu hình bảng về các cột mong muốn. Các nhật ký tương tự tồn tại cho thay đổi cấu hình chấm công, sự kiện và quy trình."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Table Config Logs", vi: "Mở Nhật ký cấu hình bảng" }, path: "company_table_config_logs_path" }
          ]
        }
      ]
    },
    {
      slug: "company-versus-branch-payment-methods",
      question: {
        en: "How do company-level and branch-level payment methods differ?",
        es: "¿En qué se diferencian los métodos de pago a nivel de empresa y a nivel de sucursal?",
        fr: "En quoi les méthodes de paiement au niveau des entreprises et des succursales diffèrent-elles?",
        id: "Bagaimana cara menggabungkan metode pembayaran tingkat-tingkat?",
        vi: "Phương thức thanh toán cấp công ty và cấp chi nhánh khác nhau thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The payment method catalog is global, but a link connects a method to your company or one branch. Company-level links are the defaults and the only ones listed on the Payments dashboard. Branch links are copied from active company methods when the branch is created and can hold their own merchant account details, so different branches can collect into different bank accounts. A branch method stays inactive until the company-level method is active.",
            es: "El catálogo de métodos de pago es global, pero un enlace conecta un método con su empresa o una sucursal. Los enlaces a nivel de empresa son los predeterminados y los únicos que aparecen en el panel de Pagos. Los enlaces de sucursales se copian de los métodos activos de la empresa cuando se crea la sucursal y pueden contener sus propios detalles de cuenta comercial, por lo que diferentes sucursales pueden realizar cobros en diferentes cuentas bancarias. Un método de sucursal permanece inactivo hasta que el método a nivel de empresa esté activo.",
            fr: "Le catalogue des méthodes de paiement est global, mais un lien relie une méthode à votre entreprise ou une branche. Les liens au niveau de l'entreprise sont les par défaut et les seuls figurant sur le tableau de bord Paiements. Les liens de branche sont copiés à partir des méthodes de l'entreprise active lorsque la branche est créée et peut contenir leurs propres détails de compte marchand, de sorte que différentes branches peuvent collecter dans différents comptes bancaires. Une méthode de branche reste inactive jusqu'à ce que la méthode au niveau de l'entreprise soit active.",
            id: "katalog metode pembayaran adalah global, tetapi link menghubungkan metode untuk perusahaan Anda atau satu cabang. Link-level company- adalah default dan satu-satunya yang terdaftar pada dasbor pembayaran. Branch link disalin dari metode perusahaan yang aktif ketika cabang dibuat dan dapat menyimpan rincian akun dagang mereka sendiri, sehingga percabangan yang berbeda dapat dikumpulkan ke rekening bank yang berbeda. Sebuah metode percabangan tetap tidak aktif sampai metode companylevel aktif.",
            vi: "Danh mục phương thức thanh toán là toàn cầu, nhưng một liên kết nối phương thức với công ty hoặc một chi nhánh. Liên kết cấp công ty là mặc định và là loại duy nhất hiện trên bảng Thanh toán. Liên kết cấp chi nhánh được sao từ các phương thức công ty đang hoạt động khi tạo chi nhánh và có thể giữ thông tin tài khoản merchant riêng, nên các chi nhánh có thể thu vào tài khoản ngân hàng khác nhau. Phương thức chi nhánh vẫn tắt cho đến khi phương thức cấp công ty hoạt động."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Payment Methods", vi: "Mở Phương thức thanh toán" }, path: "company_payment_method_appointments_path" }
          ]
        }
      ]
    },
    {
      slug: "branch-payment-activation",
      question: {
        en: "Why can’t I activate a branch payment method, and do branch methods follow later company changes?",
        es: "¿Por qué no puedo activar un método de pago en sucursal y los métodos de sucursal siguen cambios posteriores de la empresa?",
        fr: "Pourquoi puis-je activer un mode de paiement d'une succursale, et les méthodes d'une succursale suivent-elles les changements d'entreprise ultérieurs?",
        id: "Mengapa saya tidak dapat mengaktifkan metode pembayaran cabang, dan melakukan metode cabang mengikuti perubahan perusahaan kemudian?",
        vi: "Vì sao không bật được phương thức chi nhánh và phương thức chi nhánh có theo thay đổi công ty sau này không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A branch method can only be active while the same method is active at the company level; the toggle is disabled with an “enable at company level first” hint. Disabling a method at company level cascades the lifecycle status to every branch. Other changes do not cascade: branch links are copied when the branch is created, so a method activated later for the company does not automatically appear on existing branches; create it for those branches explicitly.",
            es: "Un método de sucursal sólo puede estar activo mientras el mismo método esté activo a nivel de empresa; la palanca está deshabilitada con una sugerencia de \"habilitar primero a nivel de empresa\". Al deshabilitar un método a nivel de empresa, el estado del ciclo de vida se transmite en cascada a cada sucursal. Otros cambios no se aplican en cascada: los enlaces de las sucursales se copian cuando se crea la sucursal, por lo que un método activado posteriormente para la empresa no aparece automáticamente en las sucursales existentes; créelo para esas ramas explícitamente.",
            fr: "Une méthode de branche ne peut être active que pendant que la même méthode est active au niveau de l'entreprise; la bascule est désactivée avec une pointe -enable au niveau de l'entreprise en premier. Désactivation d'une méthode au niveau de l'entreprise cascade le statut du cycle de vie à chaque branche. D'autres changements n'apparaissent pas en cascade : les liens de branche sont copiés lorsque la branche est créée, de sorte qu'une méthode activée plus tard pour l'entreprise n'apparaît pas automatiquement sur les branches existantes ; créez-la explicitement pour ces branches.",
            id: "Suatu metode percabangan hanya dapat aktif ketika metoda yang sama aktif di tingkat perusahaan; toggle dinonaktifkan dengan petunjuk \"enable at company level first\". Mematikan metode di perusahaan tingkat cascades status lifecycle untuk setiap cabang. Perubahan lain tidak berarti: batang cabang disalin ketika percabangan dibuat, jadi suatu metode diaktifkan kemudian karena perusahaan tidak secara otomatis muncul pada cabang yang ada; buat untuk cabang-cabang tersebut secara eksplisit.",
            vi: "Phương thức chi nhánh chỉ hoạt động được khi cùng phương thức đó đang hoạt động ở cấp công ty; nút bật bị vô hiệu kèm gợi ý “bật ở cấp công ty trước”. Tắt một phương thức ở cấp công ty sẽ lan trạng thái vòng đời xuống mọi chi nhánh. Các thay đổi khác không lan: liên kết chi nhánh được sao khi tạo chi nhánh, nên phương thức bật sau đó cho công ty không tự xuất hiện ở chi nhánh cũ; hãy tạo riêng cho các chi nhánh đó."
          }
        }
      ]
    },
    {
      slug: "customize-sidebar",
      question: {
        en: "How do I customize the sidebar with quick links?",
        es: "¿Cómo personalizo la barra lateral con enlaces rápidos?",
        fr: "Comment personnaliser la barre latérale avec des liens rapides ?",
        id: "Bagaimana cara menyesuaikannya dengan link cepat?",
        vi: "Làm sao tùy chỉnh thanh bên bằng liên kết nhanh?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Settings → Quick Links. The editor lets the owner create Quick Links groups and items with a name and a URL; Quick Links groups render between Operations and My Profile in the built-in sidebar for the whole company. Use an in-app path such as a filtered order list or a dashboard, not an external script. Saving refreshes the browser data and reloads the sidebar; only the owner can update this configuration.",
            es: "Abra Configuración → Enlaces rápidos. El editor permite al propietario crear grupos y elementos de vínculos rápidos con un nombre y una URL; Los grupos de vínculos rápidos se muestran entre Operaciones y Mi perfil en la barra lateral integrada para toda la empresa. Utilice una ruta dentro de la aplicación, como una lista de pedidos filtrados o un panel, no un script externo. Al guardar se actualizan los datos del navegador y se recarga la barra lateral; Sólo el propietario puede actualizar esta configuración.",
            fr: "Ouvrir les paramètres → Liens rapides. L'éditeur permet au propriétaire de créer des groupes et des éléments Quick Links avec un nom et une URL; les groupes Quick Links rendent entre Operations et My Profile dans la barre latérale intégrée pour toute l'entreprise. Utilisez un chemin in-app comme une liste d'ordres filtrés ou un tableau de bord, et non un script externe. Enregistrer rafraîchit les données du navigateur et recharge la barre latérale ; seul le propriétaire peut mettre à jour cette configuration.",
            id: "Buka Pengaturan Cepat Links. Editor memungkinkan pemilik membuat grup Quick Links dan item dengan nama dan URL; Grup Quick Links mengubah antara Operasi dan Profil Saya dalam built-in sidebar untuk seluruh perusahaan. Gunakan jalur in- app seperti daftar urutan disaring atau dasbor, bukan skrip eksternal. Menyimpan menyegarkan data peramban dan mengisi ulang bilah sisi; hanya pemilik yang dapat memutakhirkan konfigurasi ini.",
            vi: "Mở Settings → Quick Links. Trình sửa cho chủ sở hữu tạo nhóm và mục Liên Kết Nhanh với tên và URL; nhóm Liên Kết Nhanh hiện giữa Operations và My Profile trong thanh bên mặc định cho cả công ty. Dùng đường dẫn trong ứng dụng như danh sách đơn đã lọc hoặc bảng điều khiển, không dùng script bên ngoài. Lưu sẽ làm mới dữ liệu trình duyệt và tải lại thanh bên; chỉ chủ sở hữu cập nhật được cấu hình này."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Quick Links", vi: "Mở Liên kết nhanh" }, path: "company_settings_path" }
          ]
        }
      ]
    }
  ]
}
