export default {
  key: "operations_access",
  icon: "apps",
  title: {
    en: "Operations & console access",
    es: "Operaciones y acceso a la consola",
    fr: "Exploitation & accès à la console",
    id: "Akses & konsol operasi",
    vi: "Vận hành & quyền mở màn hình"
  },
  questions: [
    {
      slug: "what-are-operations",
      question: {
        en: "What are Operations, and why are there five?",
        es: "¿Qué son las Operaciones y por qué hay cinco?",
        fr: "Quelles sont les opérations, et pourquoi y en a-t-il cinq?",
        id: "Apa itu Operasi, dan mengapa ada lima?",
        vi: "Vận hành là gì và vì sao có năm loại?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Operations are full-screen working surfaces keyed by purpose, not by industry or job title: POS for taking money, Booking for reserving spaces, Inventory for warehouse stock, Reception for the front desk, and Store Manager for the branch day. A hotel and a clinic use the same five consoles; their categories, fields, locations, and permissions make the difference. That is why there is no separate “hotel mode” or “clinic mode” to configure.",
            es: "Las operaciones son superficies de trabajo de pantalla completa ordenadas por propósito, no por industria o puesto de trabajo: POS para recibir dinero, Reservas para reservar espacios, Inventario para el stock del almacén, Recepción para la recepción y Gerente de tienda para el día de la sucursal. Un hotel y una clínica utilizan las mismas cinco consolas; sus categorías, campos, ubicaciones y permisos marcan la diferencia. Es por eso que no hay un “modo hotel” o un “modo clínica” separados para configurar.",
            fr: "Les opérations sont des surfaces de travail en plein écran et non pas par l'industrie ou le titre de l'emploi : POS pour prendre de l'argent, Réservation pour réserver des espaces, Inventaire pour le stock d'entrepôt, Réception pour la réception, et Store Manager pour la journée de la succursale. Un hôtel et une clinique utilisent les mêmes cinq consoles; leurs catégories, champs, emplacements et permissions font la différence. C'est pourquoi il n'y a pas de mode d'hôtel séparé, ni de mode clinique à configurer.",
            id: "Operasi layar penuh permukaan kerja dengan tujuan, bukan oleh industri atau judul pekerjaan: POS untuk mengambil uang, Booking untuk menyimpan ruang, Inventaris untuk saham gudang, Reseption untuk meja depan, dan Manajer Toko untuk hari cabang. Sebuah hotel dan klinik menggunakan lima konsol yang sama; kategori mereka, bidang, lokasi, dan hak akses membuat perbedaan. Itulah sebabnya tidak ada \"mode hotel\" yang terpisah atau \"mode klinik\" untuk dikonfigurasi.",
            vi: "Vận hành là các màn hình làm việc toàn màn hình theo mục đích, không theo ngành hay chức danh: POS để thu tiền, Booking để đặt không gian, Inventory để quản lý tồn kho, Reception cho lễ tân và Store Manager cho ngày bán hàng của chi nhánh. Khách sạn và phòng khám dùng cùng năm màn hình; danh mục, trường, địa điểm và phân quyền tạo nên khác biệt. Vì vậy không có “chế độ khách sạn” hay “chế độ phòng khám” riêng để cấu hình."
          }
        }
      ]
    },
    {
      slug: "operation-config-and-appointment",
      question: {
        en: "What is the difference between an operation, its config, and a location appointment?",
        es: "¿Cuál es la diferencia entre una operación, su configuración y una cita de ubicación?",
        fr: "Quelle est la différence entre une opération, sa configuration et un rendez-vous?",
        id: "Apa perbedaan antara operasi, konfig nya, dan janji lokasi?",
        vi: "Sự khác nhau giữa vận hành, cấu hình và lịch tại địa điểm là gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "An operation is the company-level definition of one console, such as POS. Its config is the company-wide settings, mainly the access roles. A branch or warehouse appointment switches that operation on at one location and can narrow the roles locally. The operation config is copied to each location when it is saved, so a location starts from the company settings and may then override them until the next company-wide save. Local roles can only narrow access, never widen it.",
            es: "Una operación es la definición a nivel de empresa de una consola, como POS. Su configuración son las configuraciones de toda la empresa, principalmente los roles de acceso. Una cita en una sucursal o almacén activa esa operación en una ubicación y puede limitar las funciones a nivel local. La configuración de operación se copia en cada ubicación cuando se guarda, por lo que una ubicación comienza desde la configuración de la empresa y luego puede anularla hasta el siguiente guardado en toda la empresa. Los roles locales sólo pueden limitar el acceso, nunca ampliarlo.",
            fr: "Une opération est la définition au niveau de l'entreprise d'une console, comme POS. Sa configuration est les paramètres de l'entreprise, principalement les rôles d'accès. Un rendez-vous de succursale ou d'entrepôt commute cette opération à un seul endroit et peut réduire les rôles localement. La configuration de l'opération est copiée à chaque emplacement lorsqu'elle est enregistrée, de sorte qu'un emplacement commence à partir des paramètres de l'entreprise et peut ensuite les surcharger jusqu'à la prochaine sauvegarde de l'entreprise. Les rôles locaux ne peuvent que restreindre l'accès et ne peuvent jamais l'élargir.",
            id: "Sebuah operasi adalah definisi tingkat company- dari satu konsol, seperti POS. Konfig Its adalah companywide pengaturan, terutama peran akses. Sebuah cabang atau gudang janji switch operasi yang pada di satu lokasi dan dapat mempersempit peran lokal. Konfig operasi disalin ke setiap lokasi ketika disimpan, sehingga lokasi dimulai dari pengaturan perusahaan dan kemudian dapat menimpa mereka sampai kompany- berikutnya menyimpan lebar. Peran lokal hanya dapat mempersempit akses, tidak pernah memperlebar itu.",
            vi: "Vận hành là định nghĩa cấp công ty của một màn hình, ví dụ POS. Cấu hình của nó là cài đặt toàn công ty, chủ yếu là vai trò được truy cập. Lịch tại chi nhánh hoặc kho bật vận hành đó ở một địa điểm và có thể thu hẹp vai trò tại chỗ. Cấu hình vận hành được sao chép vào từng địa điểm khi lưu, nên địa điểm bắt đầu từ cài đặt công ty và có thể ghi đè cho đến lần lưu toàn công ty tiếp theo. Vai trò tại địa điểm chỉ có thể thu hẹp quyền, không thể mở rộng."
          }
        }
      ]
    },
    {
      slug: "new-location-operations",
      question: {
        en: "Which operations does a new branch or warehouse get?",
        es: "¿Qué operaciones recibe una nueva sucursal o almacén?",
        fr: "Quelles sont les opérations d'une nouvelle succursale ou d'un nouvel entrepôt?",
        id: "Yang operasi tidak cabang baru atau gudang mendapatkan?",
        vi: "Chi nhánh hoặc kho mới nhận những vận hành nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Every company receives the full catalog. A new branch gets appointments for the branch-scoped operations (POS, Booking, Reception, and Store Manager), and a new warehouse gets the warehouse-scoped Inventory operation. All appointments start active, so a location can work immediately; disable the ones that location does not use. If a location is missing a console, check the appointment status and the role gate before assuming the operation was never created.",
            es: "Cada empresa recibe el catálogo completo. Una nueva sucursal obtiene citas para las operaciones del ámbito de la sucursal (POS, Reservas, Recepción y Gerente de tienda), y un nuevo almacén obtiene la operación de Inventario del ámbito del almacén. Todas las citas comienzan activas, por lo que una ubicación puede funcionar de inmediato; deshabilite los que esa ubicación no utiliza. Si a una ubicación le falta una consola, verifique el estado de la cita y la puerta de funciones antes de asumir que la operación nunca se creó.",
            fr: "Chaque entreprise reçoit le catalogue complet. Une nouvelle succursale reçoit des rendez-vous pour les opérations de la succursale (POS, Réservation, Réception et Store Manager), et un nouvel entrepôt reçoit l'opération d'inventaire de la succursale. Tous les rendez-vous commencent actifs, de sorte qu'un emplacement peut fonctionner immédiatement; désactiver ceux que l'emplacement n'utilise pas. Si un emplacement manque une console, vérifiez l'état du rendez-vous et la porte de rôle avant de supposer que l'opération n'a jamais été créée.",
            id: "Setiap perusahaan menerima katalog penuh. Sebuah cabang baru mendapat janji untuk operasi branch-scoped (POS, Booking, Reseption, and Store Manager), dan sebuah gudang baru mendapat operasi gudang-scoped Inventory. Semua janji mulai aktif, sehingga lokasi dapat bekerja segera; menonaktifkan orang-orang yang lokasi tidak menggunakan. Jika sebuah lokasi hilang sebuah konsol, periksa status pertemuan dan gerbang peran sebelum mengasumsikan operasi tidak pernah dibuat.",
            vi: "Mọi công ty nhận đủ danh mục. Chi nhánh mới nhận lịch cho các vận hành theo chi nhánh (POS, Booking, Reception và Store Manager), kho mới nhận vận hành Inventory theo kho. Tất cả lịch bắt đầu ở trạng thái hoạt động, nên địa điểm dùng được ngay; hãy tắt những vận hành địa điểm đó không dùng. Nếu một địa điểm thiếu màn hình, kiểm tra trạng thái lịch và cổng vai trò trước khi cho rằng vận hành chưa được tạo."
          }
        }
      ]
    },
    {
      slug: "turn-off-operation",
      question: {
        en: "How do I turn an operation off at one location?",
        es: "¿Cómo desactivo una operación en una ubicación?",
        fr: "Comment puis-je désactiver une opération à un seul endroit?",
        id: "Bagaimana cara mematikan operasi di satu lokasi?",
        vi: "Làm sao tắt một vận hành tại một địa điểm?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Operations, find the row for that operation and location, and edit the appointment. Set the status to Inactive and save. The launch icon becomes disabled with a reason, and nobody can open that console at that location until it is active again. This is per location by design; turning an operation off for the whole company means repeating the change for each appointment.",
            es: "Abra Operaciones, busque la fila para esa operación y ubicación, y edite la cita. Establezca el estado en Inactivo y guarde. El ícono de inicio se desactiva por un motivo y nadie puede abrir esa consola en esa ubicación hasta que vuelva a estar activa. Esto es por ubicación por diseño; Desactivar una operación para toda la empresa significa repetir el cambio para cada cita.",
            fr: "Ouvrez les opérations, trouvez la ligne pour cette opération et l'emplacement, et modifiez le rendez-vous. Définir l'état à Inactive et enregistrer. L'icône de lancement devient désactivée avec une raison, et personne ne peut ouvrir cette console à cet endroit jusqu'à ce qu'elle soit encore active. Ceci est par emplacement par conception; désactiver une opération pour toute l'entreprise signifie répéter le changement pour chaque rendez-vous.",
            id: "Buka Operasi, cari baris untuk operasi dan lokasi itu, dan sunting pertemuan. Tata status ke Inaktif dan simpan. Ikon peluncuran menjadi dinonaktifkan dengan suatu alasan, dan tak seorang pun dapat membuka konsol yang di lokasi itu sampai aktif lagi. Ini adalah per lokasi dengan desain; mematikan operasi untuk seluruh perusahaan berarti mengulang perubahan untuk setiap janji.",
            vi: "Mở Vận hành, tìm dòng của vận hành và địa điểm đó, rồi sửa lịch. Đặt trạng thái thành Ngừng hoạt động và lưu. Nút mở sẽ bị vô hiệu kèm lý do, và không ai mở được màn hình đó tại địa điểm cho đến khi bật lại. Việc tắt theo từng địa điểm là có chủ đích; tắt cho toàn công ty nghĩa là lặp lại thay đổi cho từng lịch."
          }
        }
      ]
    },
    {
      slug: "control-console-roles",
      question: {
        en: "How do I control which roles can open a console?",
        es: "¿Cómo controlo qué roles pueden abrir una consola?",
        fr: "Comment puis-je contrôler quels rôles peuvent ouvrir une console ?",
        id: "Bagaimana cara mengendalikan peran mana yang bisa membuka konsol?",
        vi: "Làm sao kiểm soát vai trò nào được mở một màn hình?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Set the company-wide roles on the operation config, then narrow them on each location appointment if needed. An empty role list at the operation level means all company roles; at the location level, an empty list inherits the operation roles. The effective roles are the intersection of both levels, and launching also requires the normal permission check for the operation. If someone still cannot open a console, check the operation appointment status and their role, not only the role list.",
            es: "Establezca los roles para toda la empresa en la configuración de operación y luego limítelos en cada cita de ubicación si es necesario. Una lista de funciones vacía a nivel de operación significa todas las funciones de la empresa; a nivel de ubicación, una lista vacía hereda los roles de operación. Los roles efectivos son la intersección de ambos niveles, y el lanzamiento también requiere la verificación de permisos normal para la operación. Si alguien aún no puede abrir una consola, verifique el estado de la cita de operación y su función, no solo la lista de funciones.",
            fr: "Définissez les rôles à l'échelle de l'entreprise sur la configuration de l'exploitation, puis limitez-les sur chaque rendez-vous d'emplacement au besoin. Une liste de rôles vide au niveau de l'exploitation signifie tous les rôles de l'entreprise; au niveau de l'emplacement, une liste vide hérite des rôles d'exploitation. Les rôles efficaces sont l'intersection des deux niveaux, et le lancement nécessite également la vérification normale de l'autorisation de l'opération. Si quelqu'un ne peut toujours pas ouvrir une console, vérifiez le statut de l'opération et son rôle, pas seulement la liste de rôles.",
            id: "Set company- luas peran pada konfigurasi operasi, kemudian mempersempit pada setiap pertemuan lokasi jika diperlukan. Daftar peran kosong di tingkat operasi berarti semua peran perusahaan; di tingkat lokasi, daftar kosong mewarisi peran operasi. Peran efektif adalah persimpangan dari kedua tingkatan, dan peluncuran juga membutuhkan pemeriksaan izin normal untuk operasi. Jika seseorang masih tidak dapat membuka konsol, periksa status pertemuan operasi dan peran mereka, tidak hanya daftar peran.",
            vi: "Đặt vai trò toàn công ty trên cấu hình vận hành, sau đó thu hẹp trên từng lịch địa điểm nếu cần. Danh sách vai trò trống ở cấp vận hành nghĩa là mọi vai trò công ty; ở cấp địa điểm, danh sách trống sẽ kế thừa vai trò của vận hành. Vai trò hiệu lực là giao của cả hai cấp, và việc mở còn cần kiểm tra quyền thông thường cho vận hành. Nếu ai đó vẫn không mở được, hãy kiểm tra trạng thái lịch và vai trò của họ, không chỉ danh sách vai trò."
          }
        }
      ]
    },
    {
      slug: "save-company-operation-config",
      question: {
        en: "What happens when I save the company-wide config?",
        es: "¿Qué sucede cuando guardo la configuración de toda la empresa?",
        fr: "Que se passe-t-il quand je sauve la configuration de l'entreprise ?",
        id: "Apa yang terjadi ketika saya menyimpan perusahaan-config lebar?",
        vi: "Điều gì xảy ra khi lưu cấu hình toàn công ty?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Saving the operation config copies its settings — mainly the access roles — onto every branch and warehouse location. Any local override is replaced by the company value, and the edit page warns you before you save. The locations then keep the new company baseline until someone edits one again. If you need a location-specific exception, save the company config first, then edit that location.",
            es: "Al guardar la configuración de la operación se copia su configuración (principalmente los roles de acceso) en cada sucursal y ubicación del almacén. Cualquier anulación local se reemplaza por el valor de la empresa y la página de edición le avisa antes de guardar. Luego, las ubicaciones mantienen la nueva línea base de la empresa hasta que alguien la edite nuevamente. Si necesita una excepción específica de una ubicación, primero guarde la configuración de la empresa y luego edite esa ubicación.",
            fr: "Enregistrer l'opération config copie ses paramètres — principalement les rôles d'accès — sur chaque succursale et entrepôt. Toute redéfinition locale est remplacée par la valeur de l'entreprise, et la page d'édition vous avertit avant de sauvegarder. Les emplacements conservent ensuite la nouvelle base de l'entreprise jusqu'à ce que quelqu'un en modifie une à nouveau. Si vous avez besoin d'une exception spécifique à l'emplacement, enregistrez d'abord la configuration de l'entreprise, puis modifiez cet emplacement.",
            id: "Menyimpan konfigurasi operasi salinan settingnya - terutama peran akses - ke setiap cabang dan lokasi gudang. Setiap override lokal digantikan oleh nilai perusahaan, dan halaman penyuntingan memperingatkan Anda sebelum Anda menyimpan. Lokasi kemudian menjaga perusahaan baru baseline sampai seseorang edits satu lagi. Jika Anda memerlukan pengecualian lokal - spesifik, simpan dulu konfigurasi perusahaan, lalu sunting lokasi tersebut.",
            vi: "Lưu cấu hình vận hành sẽ sao chép cài đặt của nó — chủ yếu là vai trò truy cập — vào mọi địa điểm chi nhánh và kho. Mọi ghi đè tại địa điểm sẽ bị thay bằng giá trị công ty, và trang sửa có cảnh báo trước khi lưu. Các địa điểm sau đó giữ mức nền mới của công ty cho đến khi có người sửa lại. Nếu cần ngoại lệ theo địa điểm, hãy lưu cấu hình công ty trước, rồi sửa địa điểm đó."
          }
        }
      ]
    },
    {
      slug: "add-operation-type",
      status: "planned",
      question: {
        en: "Why can’t I add a new operation type, and why is a console missing?",
        es: "¿Por qué no puedo agregar un nuevo tipo de operación y por qué falta una consola?",
        fr: "Pourquoi puis-je ajouter un nouveau type d'opération, et pourquoi il manque une console ?",
        id: "Mengapa saya tidak bisa menambahkan jenis operasi baru, dan mengapa konsol hilang?",
        vi: "Vì sao không thể thêm loại vận hành mới và vì sao thiếu một màn hình?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The catalog is fixed at five operation types, and there is no create action in the UI. Adding one would require new server and screen development, pre-created assignments for every existing branch or warehouse, and a role gate — not just a new row. A console can appear missing for a simpler reason: the location assignment is inactive, the employee's role is not allowed, or the assignment was never created for that location. The Operations list and the launch tooltip distinguish those cases.",
            es: "El catálogo está fijado en cinco tipos de operaciones y no hay ninguna acción de creación en la interfaz de usuario. Agregar uno requeriría el desarrollo de nuevos servidores y pantallas, asignaciones creadas previamente para cada sucursal o almacén existente y una puerta de entrada de roles, no solo una nueva fila. Puede parecer que falta una consola por una razón más simple: la asignación de ubicación está inactiva, el rol del empleado no está permitido o la asignación nunca se creó para esa ubicación. La lista de Operaciones y la información sobre herramientas de inicio distinguen esos casos.",
            fr: "Le catalogue est fixé à cinq types d'opération, et il n'y a aucune action de création dans l'interface utilisateur. L'ajout d'un serveur nécessiterait le développement d'un nouveau serveur et d'un nouvel écran, des affectations pré-créées pour chaque branche ou entrepôt existant et une porte de rôle, et pas seulement une nouvelle ligne. Une console peut sembler manquante pour une raison plus simple : l'affectation à l'endroit est inactive, le rôle de l'employé n'est pas autorisé ou l'affectation n'a jamais été créée pour cet endroit. La liste des opérations et l'outil de lancement distinguent ces cas.",
            id: "Katalog tetap pada lima jenis operasi, dan tidak ada membuat tindakan di UI. Menambahkan seseorang akan memerlukan server dan pengembangan layar baru, sebelum dibuat tugas untuk setiap cabang atau gudang yang ada, dan gerbang peran - bukan hanya baris baru. Konsol dapat menghilang karena alasan yang lebih sederhana: penempatan lokasi tidak aktif, peran karyawan tidak diperbolehkan, atau tugas tidak pernah dibuat untuk lokasi tersebut. Daftar operasi dan tooltip peluncuran membedakan kasus tersebut.",
            vi: "Danh mục cố định năm loại vận hành và không có thao tác tạo trên giao diện. Thêm loại mới sẽ cần phát triển máy chủ và màn hình mới, tạo sẵn phân công cho mọi chi nhánh/kho hiện có, và cổng vai trò — không chỉ một dòng mới. Một màn hình có thể trông như thiếu vì lý do đơn giản hơn: phân công tại địa điểm đang tắt, vai trò nhân viên không được phép, hoặc phân công chưa từng được tạo cho địa điểm đó. Danh sách Vận hành và chú thích nút mở phân biệt các trường hợp này."
          }
        }
      ]
    }
  ]
}
