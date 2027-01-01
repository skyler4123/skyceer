export default {
  key: "getting_started",
  icon: "rocket_launch",
  title: {
    en: "Getting started & company setup",
    vi: "Bắt đầu & thiết lập công ty",
    es: "Introducción y configuración de la empresa",
    fr: "Démarrage & configuration de l'entreprise",
    id: "Memulai penataan & perusahaan"
  },
  questions: [
    {
      slug: "what-is-the-app",
      question: {
        en: "What is the app, and what can one company workspace manage?",
        vi: "Ứng dụng là gì và một không gian công ty quản lý được những gì?",
        es: "¿Qué es la aplicación y qué puede gestionar el espacio de trabajo de una empresa?",
        fr: "Qu'est-ce que l'application, et que peut gérer un espace de travail d'une entreprise?",
        id: "Aplikasinya, dan apa yang bisa mengelola area kerja perusahaan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The app is a multi-tenant business management platform. One company workspace holds selling, stock, people, operations, money, and settings, while branches and warehouses are locations inside that company. Every record belongs to exactly one company, so another company never sees your products, customers, orders, or employees. The same platform serves retail, hospitality, clinics, schools, and offices; what changes is your categories, custom fields, locations, and permissions — not the core screens.",
            vi: "Ứng dụng là nền tảng quản trị doanh nghiệp đa công ty (multi-tenant). Mỗi không gian công ty quản lý bán hàng, tồn kho, nhân sự, vận hành, tiền và cấu hình; chi nhánh và kho chỉ là các địa điểm bên trong công ty. Mọi bản ghi thuộc đúng một công ty, nên công ty khác không thể thấy sản phẩm, khách hàng, đơn hàng hay nhân viên của bạn. Cùng một nền tảng phục vụ bán lẻ, khách sạn, phòng khám, trường học và văn phòng; điều khác nhau là danh mục, trường tùy chỉnh, địa điểm và phân quyền — không phải các màn hình cốt lõi.",
            es: "La aplicación es una plataforma de gestión empresarial multiinquilino. El espacio de trabajo de una empresa contiene ventas, existencias, personas, operaciones, dinero y entornos, mientras que las sucursales y los almacenes son ubicaciones dentro de esa empresa. Cada registro pertenece exactamente a una empresa, por lo que otra empresa nunca ve sus productos, clientes, pedidos o empleados. La misma plataforma presta servicios al comercio minorista, hostelería, clínicas, escuelas y oficinas; lo que cambia son sus categorías, campos personalizados, ubicaciones y permisos, no las pantallas principales.",
            fr: "L'application est une plate-forme de gestion d'entreprise à plusieurs locataires. Un espace de travail d'une entreprise détient la vente, les actions, les personnes, les opérations, l'argent et les paramètres, tandis que les succursales et les entrepôts sont des endroits à l'intérieur de cette entreprise. Chaque disque appartient exactement à une entreprise, donc une autre entreprise ne voit jamais vos produits, clients, commandes ou employés. La même plateforme sert le commerce de détail, l'accueil, les cliniques, les écoles et les bureaux; ce qui change est vos catégories, les champs personnalisés, les emplacements et les permissions — pas les écrans de base.",
            id: "Aplikasi ini adalah platform manajemen bisnis multi-penyewa. Satu area kerja perusahaan memegang penjualan, saham, orang, operasi, uang, dan pengaturan, sementara cabang dan gudang adalah lokasi di dalam perusahaan itu. Setiap catatan milik satu perusahaan, jadi perusahaan lain tidak pernah melihat produk, pelanggan, perintah, atau karyawan. Platform yang sama melayani ritel, keramahan, klinik, sekolah, dan kantor; apa yang berubah adalah kategori, bidang kustom, lokasi, dan izin - bukan layar inti."
          }
        },
        {
          type: "note",
          text: {
            en: "A company is the data boundary. Branches and warehouses are locations inside it, not separate tenants.",
            vi: "Công ty là ranh giới dữ liệu. Chi nhánh và kho là các địa điểm bên trong công ty, không phải các tenant riêng.",
            es: "Una empresa es la frontera de los datos. Las sucursales y los almacenes son ubicaciones dentro del mismo, no inquilinos separados.",
            fr: "Une entreprise est la limite des données. Les succursales et les entrepôts sont des endroits à l'intérieur, pas des locataires séparés.",
            id: "Sebuah perusahaan adalah batas data. Branches dan gudang adalah lokasi di dalamnya, bukan penyewa terpisah."
          }
        }
      ]
    },
    {
      slug: "create-account-and-company",
      question: {
        en: "How do I create an account and set up my company?",
        vi: "Làm thế nào để tạo tài khoản và thiết lập công ty?",
        es: "¿Cómo creo una cuenta y configuro mi empresa?",
        fr: "Comment créer un compte et configurer mon entreprise ?",
        id: "Bagaimana saya membuat akun dan mendirikan perusahaan saya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Create your user account from the sign-up page with an email address and password. The account is the login, not the company: once you are signed in, create the company if your account is allowed to do so, or open the company you were added to. When the company is created, the app creates the owner employee, roles, categories, policies, operations, and a promotional credit balance so the workspace is usable immediately.",
            vi: "Tạo tài khoản người dùng từ trang đăng ký bằng email và mật khẩu. Tài khoản là thông tin đăng nhập, không phải công ty: sau khi đăng nhập, hãy tạo công ty nếu tài khoản của bạn được phép, hoặc mở công ty mà bạn được thêm vào. Khi công ty được tạo, ứng dụng tự tạo nhân viên Owner, vai trò, danh mục, chính sách, vận hành và số dư tín dụng khuyến mãi để không gian làm việc dùng được ngay.",
            es: "Cree su cuenta de usuario desde la página de registro con una dirección de correo electrónico y contraseña. La cuenta es el inicio de sesión, no la empresa: una vez que haya iniciado sesión, cree la empresa si su cuenta tiene permiso para hacerlo, o abra la empresa a la que fue agregado. Cuando se crea la empresa, la aplicación crea el empleado propietario, roles, categorías, políticas, operaciones y un saldo de crédito promocional para que el espacio de trabajo se pueda utilizar de inmediato.",
            fr: "Créez votre compte utilisateur à partir de la page d'inscription avec une adresse e-mail et un mot de passe. Le compte est le login, pas l'entreprise: une fois que vous êtes connecté, créez l'entreprise si votre compte est autorisé à le faire, ou ouvrez l'entreprise à laquelle vous avez été ajouté. Lorsque l'entreprise est créée, l'application crée l'employé propriétaire, les rôles, les catégories, les politiques, les opérations et un solde de crédit promotionnel afin que l'espace de travail soit immédiatement utilisable.",
            id: "Buat akun pengguna Anda dari halaman tanda tangan dengan alamat email dan kata sandi. Rekening ini adalah login, bukan perusahaan: setelah Anda masuk, buat perusahaan jika akun Anda diizinkan untuk melakukannya, atau buka perusahaan yang Anda tambahkan. Ketika perusahaan dibuat, aplikasi menciptakan karyawan pemilik, peran, kategori, kebijakan, operasi, dan saldo kredit promosi sehingga ruang kerja dapat segera digunakan."
          }
        },
        {
          type: "steps",
          items: [
            { en: "Sign up with your email address and a password.", vi: "Đăng ký bằng email và mật khẩu." },
            { en: "Create the company and enter its name, country, currency, and timezone.", vi: "Tạo công ty và nhập tên, quốc gia, tiền tệ và múi giờ." },
            { en: "Open Settings → Company to add the logo and contact details.", vi: "Mở Settings → Company để thêm logo và thông tin liên hệ." },
            { en: "Add your first branch, then create employees. The owner can also give an employee a login and send a password setup link.", vi: "Thêm chi nhánh đầu tiên, sau đó tạo nhân viên. Chủ công ty cũng có thể cấp tài khoản đăng nhập cho nhân viên và gửi liên kết đặt mật khẩu." }
          ]
        }
      ]
    },
    {
      slug: "what-is-created-automatically",
      question: {
        en: "What does the app create automatically when a company is created?",
        vi: "Ứng dụng tự tạo những gì khi một công ty được tạo?",
        es: "¿Qué crea la aplicación automáticamente cuando se crea una empresa?",
        fr: "Que crée l'application automatiquement lorsqu'une entreprise est créée ?",
        id: "Apa yang diciptakan aplikasi secara otomatis ketika sebuah perusahaan diciptakan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A new company starts with the records it needs to be usable: an Owner employee and Owner role, the standard roles and policies, categories with their dynamic property mappings and table layouts, the five operations, payment methods for the company's country, and a company wallet with a promotional credit balance. Each branch or warehouse you add receives its own operation appointments, and each branch receives payment-method appointments. You do not need to build these by hand before your first sale.",
            vi: "Công ty mới được tạo sẵn các bản ghi cần thiết để dùng được: nhân viên Owner và vai trò Owner, các vai trò và chính sách chuẩn, danh mục kèm ánh xạ thuộc tính động và bố cục bảng, năm vận hành, phương thức thanh toán theo quốc gia và ví công ty với số dư tín dụng khuyến mãi. Mỗi chi nhánh hoặc kho bạn thêm sẽ nhận các lịch vận hành riêng, và mỗi chi nhánh nhận các phương thức thanh toán riêng. Bạn không cần tạo tay những thứ này trước lần bán đầu tiên.",
            es: "Una nueva empresa comienza con los registros que necesita para ser utilizable: un empleado propietario y una función de propietario, las funciones y políticas estándar, las categorías con sus asignaciones dinámicas de propiedades y diseños de tablas, las cinco operaciones, los métodos de pago para el país de la empresa y una billetera de la empresa con un saldo de crédito promocional. Cada sucursal o almacén que agregue recibe sus propias citas de operación y cada sucursal recibe citas de métodos de pago. No es necesario que los construyas a mano antes de tu primera venta.",
            fr: "Une nouvelle entreprise commence par les dossiers qu'elle doit être utilisable : un rôle d'employé propriétaire et de propriétaire, les rôles et les politiques standard, les catégories avec leurs mappages dynamiques de propriétés et de tableaux, les cinq opérations, les méthodes de paiement pour le pays de l'entreprise, et un portefeuille d'entreprise avec un solde de crédit promotionnel. Chaque succursale ou entrepôt que vous ajoutez reçoit ses propres rendez-vous d'exploitation, et chaque succursale reçoit des rendez-vous de méthode de paiement. Vous n'avez pas besoin de les construire à la main avant votre première vente.",
            id: "Sebuah perusahaan baru dimulai dengan catatan yang perlu digunakan: sebuah peran pemilik dan pegawai, peran standar dan kebijakan, kategori dengan pemetaan properti dinamis dan peralatan makan mereka, lima operasi, metode pembayaran untuk negara perusahaan, dan dompet perusahaan dengan saldo kredit promosi. Setiap cabang atau gudang Anda menambahkan menerima janji operasi sendiri, dan setiap cabang menerima janji pembayaran-metode. Anda tidak perlu membangun ini dengan tangan sebelum penjualan pertama Anda."
          }
        },
        {
          type: "note",
          text: {
            en: "Automatic records are a starting point, not a finished configuration. Review roles, categories, and payment methods before staff sign in.",
            vi: "Các bản ghi tự động chỉ là điểm khởi đầu, không phải cấu hình hoàn chỉnh. Hãy xem lại vai trò, danh mục và phương thức thanh toán trước khi nhân viên đăng nhập.",
            es: "Los registros automáticos son un punto de partida, no una configuración terminada. Revise los roles, categorías y métodos de pago antes de que el personal inicie sesión.",
            fr: "Les enregistrements automatiques sont un point de départ, pas une configuration terminée. Examiner les rôles, les catégories et les méthodes de paiement avant l'inscription du personnel.",
            id: "Catatan otomatis adalah titik awal, bukan konfigurasi selesai. Review peran, kategori, dan metode pembayaran sebelum staf masuk"
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Operations", vi: "Mở Vận hành" }, path: "company_operations_path" },
            { label: { en: "Open Roles", vi: "Mở Vai trò" }, path: "company_roles_path" }
          ]
        }
      ]
    },
    {
      slug: "user-versus-employee",
      question: {
        en: "What is the difference between a User and an Employee?",
        vi: "Sự khác nhau giữa User và Nhân viên là gì?",
        es: "¿Cuál es la diferencia entre un Usuario y un Empleado?",
        fr: "Quelle est la différence entre un utilisateur et un employé?",
        id: "Apa perbedaan antara Pengguna dan Karyawan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A User is a login identity: an email address, password, session, and access to one or more companies. An Employee is a company record: the person's name, role, branch, category, shifts, attendance, payroll, and permissions inside that company. A User can be linked to an Employee, but an Employee can exist without a login — useful for staff who never sign in. Only the company owner can create a login for an employee. The employee sets their own password from a 15-minute email link; nobody, including the owner, sees the generated password. A login belongs to one owner and cannot be shared across owners. If the same person works for two companies owned by the same owner, they can have one User and one Employee record in each company.",
            vi: "User là danh tính đăng nhập: email, mật khẩu, phiên làm việc và quyền truy cập một hoặc nhiều công ty. Nhân viên là bản ghi trong công ty: họ tên, vai trò, chi nhánh, danh mục, ca làm, chấm công, bảng lương và quyền bên trong công ty đó. User có thể được liên kết với Nhân viên, nhưng Nhân viên có thể tồn tại mà không cần đăng nhập — hữu ích cho nhân sự không bao giờ đăng nhập. Chỉ chủ công ty mới có thể tạo tài khoản đăng nhập cho nhân viên. Nhân viên tự đặt mật khẩu qua liên kết email có hiệu lực 15 phút; không ai, kể cả chủ công ty, thấy mật khẩu được tạo. Tài khoản đăng nhập thuộc về một chủ công ty và không thể chia sẻ giữa các chủ khác nhau. Nếu cùng một người làm cho hai công ty của cùng một chủ, họ có một User và một bản ghi Nhân viên ở mỗi công ty.",
            es: "Un Usuario es una identidad de inicio de sesión: una dirección de correo electrónico, contraseña, sesión y acceso a una o más empresas. Un Empleado es un registro de la empresa: el nombre de la persona, función, rama, categoría, turnos, asistencia, nómina y permisos dentro de esa empresa. Un usuario puede vincularse a un empleado, pero un empleado puede existir sin un inicio de sesión, lo que resulta útil para el personal que nunca inicia sesión. Solo el propietario de la empresa puede crear un inicio de sesión para un empleado. El empleado establece su propia contraseña a partir de un enlace de correo electrónico de 15 minutos; nadie, incluido el propietario, ve la contraseña generada. Un inicio de sesión pertenece a un propietario y no se puede compartir entre propietarios. Si una misma persona trabaja para dos empresas del mismo propietario, podrá tener un registro de Usuario y un registro de Empleado en cada empresa.",
            fr: "Un Utilisateur est une identité de connexion : adresse électronique, mot de passe, session et accès à une ou plusieurs entreprises. Un employé est un dossier de l'entreprise : le nom, le rôle, la succursale, la catégorie, les quarts, la présence, la paie et les autorisations de la personne à l'intérieur de l'entreprise. Un Utilisateur peut être lié à un Employé, mais un Employé peut exister sans login — utile pour le personnel qui ne se connecte jamais. Seul le propriétaire de l'entreprise peut créer une connexion pour un employé. L'employé définit son propre mot de passe à partir d'un lien électronique de 15 minutes; personne, y compris le propriétaire, ne voit le mot de passe généré. Une connexion appartient à un seul propriétaire et ne peut pas être partagée entre les propriétaires. Si la même personne travaille pour deux entreprises appartenant au même propriétaire, elle peut avoir un dossier utilisateur et un dossier employé dans chaque entreprise.",
            id: "Pengguna adalah identitas login: alamat email, kata sandi, sesi, dan akses ke satu atau lebih perusahaan. Seorang Karyawan adalah catatan perusahaan: nama perusahaan, peran, cabang, kategori, pergeseran, kehadiran, gaji, dan hak akses di dalam perusahaan itu. Pengguna dapat dihubungkan dengan Karyawan, tapi Karyawan dapat ada tanpa log masuk - berguna bagi staf yang tidak pernah masuk Hanya pemilik perusahaan yang bisa membuat login untuk karyawan. Karyawan menetapkan sandi mereka sendiri dari link email 15 menit; tak seorang pun, termasuk pemiliknya, melihat sandi yang dihasilkan. Log masuk milik satu pemilik dan tidak dapat dibagikan ke pemilik lain. Jika orang yang sama bekerja untuk dua perusahaan yang dimiliki oleh pemilik yang sama, mereka dapat memiliki satu Pengguna dan satu Rekor Karyawan di setiap perusahaan."
          }
        },
        {
          type: "note",
          text: {
            en: "Removing a login does not delete the employee's history. Removing an employee is a company record change and affects their shifts, attendance, and payroll access.",
            vi: "Xóa đăng nhập không xóa lịch sử của nhân viên. Xóa nhân viên là thay đổi bản ghi công ty và ảnh hưởng đến ca làm, chấm công và quyền xem bảng lương của họ.",
            es: "Eliminar un inicio de sesión no elimina el historial del empleado. Eliminar a un empleado es un cambio en los registros de la empresa y afecta sus turnos, asistencia y acceso a la nómina.",
            fr: "Supprimer une connexion ne supprime pas l'historique de l'employé. L'enlèvement d'un employé est un changement de dossier de l'entreprise et affecte leurs quarts, leur présence et leur accès à la paie.",
            id: "Menghapus log masuk tidak menghapus sejarah karyawan. Menghapus karyawan adalah catatan perubahan perusahaan dan mempengaruhi pergeseran mereka, kehadiran, dan akses gaji."
          }
        }
      ]
    },
    {
      slug: "owner-role-and-transfer",
      status: "planned",
      question: {
        en: "What is the Owner role, and can ownership be transferred?",
        vi: "Vai trò Owner là gì và có thể chuyển quyền sở hữu không?",
        es: "¿Cuál es la función del propietario? ¿Se puede transferir la propiedad?",
        fr: "Quel est le rôle du propriétaire et la propriété peut-elle être transférée ?",
        id: "Apa peran Owner, dan bisakah kepemilikannya dialihkan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The Owner role is the company's protected top-level role. The owner bypasses permission checks, cannot be renamed or deleted through the UI, and is the only role that can manage certain company settings. Ownership transfer is not available yet: there is no screen to move the Owner role to another employee, and the owner record is created with the company. Until that changes, contact support if the owner must change; this answer will be updated when transfer ships.",
            vi: "Vai trò Owner là vai trò cấp cao nhất được bảo vệ của công ty. Owner bỏ qua kiểm tra quyền, không thể đổi tên hoặc xóa qua giao diện, và là vai trò duy nhất quản lý được một số cài đặt công ty. Hiện chưa hỗ trợ chuyển quyền sở hữu: không có màn hình chuyển vai trò Owner sang nhân viên khác, và bản ghi owner được tạo cùng công ty. Trong thời gian đó, hãy liên hệ hỗ trợ nếu cần đổi owner; câu trả lời này sẽ được cập nhật khi tính năng chuyển quyền ra mắt.",
            es: "La función de Propietario es la función de nivel superior protegida de la empresa. El propietario omite las comprobaciones de permisos, no se le puede cambiar el nombre ni eliminarlo a través de la interfaz de usuario y es el único rol que puede administrar determinadas configuraciones de la empresa. La transferencia de propiedad aún no está disponible: no hay una pantalla para mover el rol de Propietario a otro empleado y el registro de propietario se crea con la empresa. Hasta que eso cambie, comuníquese con el soporte si el propietario debe cambiar; Esta respuesta se actualizará cuando esté disponible la transferencia.",
            fr: "Le rôle de propriétaire est le rôle de haut niveau protégé de l'entreprise. Le propriétaire contourne les vérifications de permission, ne peut pas être renommé ou supprimé par l'interface utilisateur, et est le seul rôle qui peut gérer certains paramètres de l'entreprise. Le transfert de propriété n'est pas encore disponible : il n'y a pas d'écran pour transférer le rôle de propriétaire à un autre employé, et le dossier du propriétaire est créé avec l'entreprise. Jusqu'à ce que cela change, contactez le support si le propriétaire doit changer; cette réponse sera mise à jour lors du transfert des navires.",
            id: "Peran Pemilik adalah peran top-level yang dilindungi perusahaan. Pemilik melewati pemeriksaan izin, tidak dapat diubah nama atau dihapus melalui UI, dan adalah satu-satunya peran yang dapat mengelola pengaturan perusahaan tertentu. Transfer kepemilikan belum tersedia: tidak ada layar untuk memindahkan peran Pemilik ke karyawan lain, dan catatan pemilik dibuat dengan perusahaan. Sampai perubahan itu, dukungan kontak jika pemilik harus berubah; jawaban ini akan diperbarui ketika transfer kapal."
          }
        }
      ]
    },
    {
      slug: "branch-versus-warehouse",
      question: {
        en: "What is the difference between a branch and a warehouse?",
        vi: "Sự khác nhau giữa chi nhánh và kho là gì?",
        es: "¿Cuál es la diferencia entre una sucursal y un almacén?",
        fr: "Quelle est la différence entre une succursale et un entrepôt?",
        id: "Apa perbedaan antara cabang dan gudang?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A branch is a selling or service location: the shop, restaurant, clinic, hotel front desk, or office where customers are served. It owns employees, orders, payment methods, facilities, and branch-scoped operations such as POS and Booking. A warehouse is a stock-holding location: it owns stock rows and every import, export, transfer, adjustment, and cycle count. A branch can have one or more warehouses, and stock always belongs to a warehouse — never directly to a branch. This is why a branch can sell a product while the quantity lives in a warehouse ledger.",
            vi: "Chi nhánh là địa điểm bán hàng hoặc phục vụ: cửa hàng, nhà hàng, phòng khám, quầy lễ tân khách sạn hoặc văn phòng nơi tiếp khách. Chi nhánh sở hữu nhân viên, đơn hàng, phương thức thanh toán, cơ sở vật chất và các vận hành theo chi nhánh như POS và Booking. Kho là địa điểm giữ tồn kho: kho sở hữu các dòng tồn và mọi phiếu nhập, xuất, chuyển, điều chỉnh và kiểm kê. Một chi nhánh có thể có một hoặc nhiều kho, và tồn kho luôn thuộc về kho — không bao giờ thuộc trực tiếp chi nhánh. Vì vậy chi nhánh có thể bán sản phẩm trong khi số lượng nằm trong sổ kho.",
            es: "Una sucursal es un lugar de venta o servicio: la tienda, el restaurante, la clínica, la recepción del hotel o la oficina donde se atiende a los clientes. Posee empleados, pedidos, métodos de pago, instalaciones y operaciones en el ámbito de las sucursales, como POS y Booking. Un almacén es un lugar de almacenamiento de existencias: posee filas de existencias y cada importación, exportación, transferencia, ajuste y recuento de ciclos. Una sucursal puede tener uno o más almacenes, y el stock siempre pertenece a un almacén, nunca directamente a una sucursal. Esta es la razón por la que una sucursal puede vender un producto mientras la cantidad se encuentra en un libro mayor de almacén.",
            fr: "Une succursale est un lieu de vente ou de service : la boutique, le restaurant, la clinique, la réception de l'hôtel ou le bureau où les clients sont servis. Elle possède des employés, des commandes, des méthodes de paiement, des installations et des activités de branche telles que POS et Booking. Un entrepôt est un lieu de stockage : il possède des rangées de stocks et chaque importation, exportation, transfert, ajustement et compte de cycle. Une succursale peut avoir un ou plusieurs entrepôts, et le stock appartient toujours à un entrepôt — jamais directement à une succursale. C'est pourquoi une succursale peut vendre un produit pendant que la quantité vit dans un registre d'entrepôt.",
            id: "Cabang adalah tempat penjualan atau layanan: toko, restoran, klinik, meja depan hotel, atau kantor di mana pelanggan dilayani. Ia memiliki karyawan, perintah, metode pembayaran, fasilitas, dan cabang operasi scoped seperti POS dan Booking. Sebuah gudang adalah lokasi penyimpanan: memiliki baris stok dan setiap impor, ekspor, transfer, penyesuaian, dan jumlah siklus. Sebuah cabang dapat memiliki satu atau lebih gudang, dan saham selalu milik gudang - tidak pernah langsung ke cabang. Inilah sebabnya mengapa cabang dapat menjual produk sementara kuantitas hidup dalam buku besar gudang."
          }
        }
      ]
    },
    {
      slug: "recommended-setup-order",
      question: {
        en: "What is the recommended setup order for a new company?",
        vi: "Thứ tự thiết lập đề xuất cho công ty mới là gì?",
        es: "¿Cuál es el orden de instalación recomendado para una nueva empresa?",
        fr: "Quel est l'ordre de configuration recommandé pour une nouvelle entreprise?",
        id: "Apa perintah pengaturan yang direkomendasikan untuk perusahaan baru?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use this order to avoid rework. Every step can be changed later, but doing the structure first means you do not have to re-enter products, stock, or employees after the layout changes.",
            vi: "Hãy dùng thứ tự này để tránh làm lại. Mọi bước đều có thể thay đổi sau, nhưng làm cấu trúc trước giúp bạn không phải nhập lại sản phẩm, tồn kho hay nhân viên khi bố cục thay đổi.",
            es: "Utilice este orden para evitar retrabajos. Cada paso se puede cambiar más adelante, pero hacer la estructura primero significa que no es necesario volver a ingresar productos, existencias o empleados después de que cambie el diseño.",
            fr: "Utilisez cet ordre pour éviter de retravailler. Chaque étape peut être changée plus tard, mais faire la structure d'abord signifie que vous n'avez pas à rentrer les produits, les stocks, ou les employés après les changements de disposition.",
            id: "Gunakan perintah ini untuk menghindari pekerjaan ulang. Setiap langkah dapat diubah kemudian, tapi melakukan struktur pertama berarti Anda tidak perlu memasukkan kembali produk, saham, atau karyawan setelah perubahan tata letak."
          }
        },
        {
          type: "steps",
          items: [
            { en: "Company details: name, country, currency, timezone, logo, and contact information.", vi: "Thông tin công ty: tên, quốc gia, tiền tệ, múi giờ, logo và thông tin liên hệ." },
            { en: "Locations: create branches first, then the warehouses that hold their stock.", vi: "Địa điểm: tạo chi nhánh trước, sau đó tạo các kho giữ tồn." },
            { en: "People: departments and employee groups, then employees and their roles.", vi: "Nhân sự: phòng ban và nhóm nhân viên, sau đó nhân viên và vai trò." },
            { en: "Permissions: review roles and policies before staff sign in.", vi: "Phân quyền: xem lại vai trò và chính sách trước khi nhân viên đăng nhập." },
            { en: "Catalog: categories and dynamic fields, then products, services, and suppliers.", vi: "Danh mục: danh mục và trường động, sau đó sản phẩm, dịch vụ và nhà cung cấp." },
            { en: "Stock: open stock rows and receive the opening quantities.", vi: "Tồn kho: mở các dòng tồn và nhập số lượng ban đầu." },
            { en: "Money: tax configuration, payment methods, and discounts.", vi: "Tiền: cấu hình thuế, phương thức thanh toán và giảm giá." },
            { en: "Operations: activate the consoles each location needs and choose their roles.", vi: "Vận hành: bật các màn hình từng địa điểm cần và chọn vai trò được dùng." },
            { en: "Test: sell one product, take one payment, and print one receipt.", vi: "Kiểm tra: bán một sản phẩm, thu một khoản thanh toán và in một biên lai." }
          ]
        }
      ]
    },
    {
      slug: "roles-policies-permissions",
      question: {
        en: "How do roles, policies, and permissions decide what I can see?",
        vi: "Vai trò, chính sách và quyền quyết định tôi thấy được gì như thế nào?",
        es: "¿Cómo deciden los roles, las políticas y los permisos lo que puedo ver?",
        fr: "Comment les rôles, les politiques et les autorisations décident-ils ce que je peux voir?",
        id: "Bagaimana peran, kebijakan, dan hak memutuskan apa yang bisa kulihat?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A role is a named bundle of policies assigned to an employee. A policy grants one action on one resource — for example, 'read Products' or 'update Orders' — and may carry tag conditions that narrow it to records with a specific tag. Permissions are the effective rights produced by the employee's roles; every company request is checked against them, and the Owner bypasses the check. Inactive policy appointments do not grant access, and permission changes are recorded in Permission Logs. If a page is missing for someone, start by checking their role and the policy's active state, not by creating a new role.",
            vi: "Vai trò là một nhóm chính sách được gán cho nhân viên. Mỗi chính sách cấp một hành động trên một tài nguyên — ví dụ 'xem Sản phẩm' hoặc 'sửa Đơn hàng' — và có thể kèm điều kiện thẻ để giới hạn cho bản ghi có thẻ cụ thể. Quyền là các quyền hiệu lực do vai trò của nhân viên tạo ra; mọi yêu cầu trong công ty đều được kiểm tra theo đó, và Owner bỏ qua kiểm tra. Các liên kết chính sách không hoạt động sẽ không cấp quyền, và thay đổi quyền được ghi trong Nhật ký quyền. Nếu ai đó thiếu một trang, hãy kiểm tra vai trò và trạng thái hoạt động của chính sách trước, đừng tạo vai trò mới ngay.",
            es: "Un rol es un conjunto de políticas con nombre asignado a un empleado. Una política otorga una acción en un recurso (por ejemplo, \"leer Productos\" o \"actualizar Pedidos\") y puede incluir condiciones de etiqueta que la limiten a registros con una etiqueta específica. Los permisos son los derechos efectivos producidos por los roles del empleado; cada solicitud de la empresa se compara con ellos y el propietario pasa por alto la verificación. Las citas de políticas inactivas no otorgan acceso y los cambios de permisos se registran en los registros de permisos. Si falta una página para alguien, comience verificando su función y el estado activo de la política, no creando una nueva función.",
            fr: "Un rôle est un ensemble nommé de politiques attribuées à un employé. Une politique accorde une action sur une ressource — par exemple, les « produits de lecture » ou les « ordres de mise à jour » — et peut comporter des conditions d'étiquette qui la limitent aux enregistrements portant une étiquette spécifique. Les autorisations sont les droits effectifs produits par les rôles de l'employé; chaque demande d'entreprise est vérifiée contre eux, et le propriétaire contourne la vérification. Les nominations inactives dans le cadre de la politique n'accordent pas d'accès, et les modifications aux autorisations sont consignées dans les registres de permission. Si une page manque pour quelqu'un, commencez par vérifier son rôle et l'état actif de la politique, et non par créer un nouveau rôle.",
            id: "Peran adalah bundel bernama kebijakan ditugaskan untuk karyawan. Kebijakan memberikan satu aksi pada satu sumber daya - misalnya, 'read Products' atau 'update Order' - dan mungkin membawa kondisi tag yang mempersempit untuk merekam dengan tag tertentu. Izin adalah hak-hak efektif yang dihasilkan oleh peran karyawan; setiap permintaan perusahaan diperiksa terhadap mereka, dan pemilik bypass cek. Janji kebijakan tidak aktif tidak memberikan akses, dan perubahan ijin direkam dalam logs izin. Jika halaman hilang bagi seseorang, mulailah dengan memeriksa peran mereka dan keadaan aktif kebijakan, bukan dengan menciptakan peran baru."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Permissions", vi: "Mở Phân quyền" }, path: "company_permissions_path" },
            { label: { en: "Open Permission Logs", vi: "Mở Nhật ký quyền" }, path: "company_permission_logs_path" }
          ]
        }
      ]
    }
  ]
}
