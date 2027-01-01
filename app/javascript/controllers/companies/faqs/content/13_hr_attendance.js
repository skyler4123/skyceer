export default {
  key: "hr_attendance",
  icon: "schedule",
  title: {
    en: "HR: shifts & attendance",
    vi: "Nhân sự: ca làm & chấm công",
    es: "RRHH: turnos y asistencia",
    fr: "RH : équipes et présence",
    id: "HR: shift & kehadiran"
  },
  questions: [
    {
      slug: "shift-template-versus-scheduled-shift",
      question: {
        en: "What is a shift template vs a scheduled shift?",
        vi: "Mẫu ca và ca đã lên lịch khác nhau thế nào?",
        es: "¿Qué es una plantilla de turno frente a un turno programado?",
        fr: "Qu'est-ce qu'un modèle de changement par rapport à un changement prévu?",
        id: "Apa yang dimaksud dengan pergeseran template vs shift yang dijadwalkan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A shift template is a reusable definition: a name, start and end time, grace period, and unpaid break. A scheduled shift applies that template to one employee on one work date, with expected start and end times and a status. Templates let you change the shape of a shift once; scheduled shifts are the actual roster the attendance engine compares against. Editing a template does not rewrite past attendance days.",
            vi: "Mẫu ca là định nghĩa dùng lại: tên, giờ bắt đầu và kết thúc, thời gian ân hạn và nghỉ không lương. Ca đã lên lịch áp mẫu đó cho một nhân viên vào một ngày làm việc, với giờ bắt đầu và kết thúc dự kiến cùng trạng thái. Mẫu giúp đổi hình dạng ca một lần; ca đã lên lịch là lịch thực tế mà bộ máy chấm công so sánh. Sửa mẫu không viết lại các ngày chấm công đã qua.",
            es: "Una plantilla de turno es una definición reutilizable: un nombre, hora de inicio y finalización, período de gracia y descanso no remunerado. Un turno programado aplica esa plantilla a un empleado en una fecha de trabajo, con horas de inicio y finalización previstas y un estado. Las plantillas te permiten cambiar la forma de un turno una vez; Los turnos programados son la lista real con la que se compara el motor de asistencia. Editar una plantilla no reescribe los días de asistencia pasados.",
            fr: "Un modèle de poste est une définition réutilisable : nom, heure de début et de fin, période de grâce et pause non rémunérée. Un poste prévu s'applique à un employé à une date de travail, avec les heures de début et de fin prévues et un statut. Les modèles vous permettent de changer la forme d'un quart une fois; les quarts programmés sont la liste réelle du moteur de présence se compare à. Modifier un modèle ne réécrit pas les jours passés de présence.",
            id: "Sebuah pergeseran template adalah definisi yang dapat digunakan ulang: nama, awal dan akhir waktu, periode rahmat, dan istirahat yang belum dibayar. Sebuah pergeseran dijadwalkan berlaku bahwa template untuk satu karyawan pada satu tanggal kerja, dengan awal dan waktu akhir dan status yang diharapkan. Templat memungkinkan Anda mengubah bentuk pergeseran sekali; jadwal shift adalah daftar sebenarnya mesin kehadiran dibandingkan dengan. Menyunting sebuah template tidak menulis ulang masa lalu kehadiran hari."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Shift Templates", vi: "Mở Mẫu ca" }, path: "company_shift_templates_path" },
            { label: { en: "Open Shifts", vi: "Mở Ca làm" }, path: "company_scheduled_shifts_path" }
          ]
        }
      ]
    },
    {
      slug: "employee-check-in-out",
      question: {
        en: "How do employees check in and out?",
        vi: "Nhân viên chấm công vào và ra thế nào?",
        es: "¿Cómo hacen el check-in y el check-out de los empleados?",
        fr: "Comment les employés entrent-ils et sortent-ils?",
        id: "Bagaimana karyawan check-in dan out?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Employees check in from the mobile app's Home screen; the action creates a permanent attendance record with the time, GPS position, and device context. The check-out service exists in the platform, but the mobile screen currently exposes check-in only, so a missing check-out becomes a manager follow-up or an attendance request. Web dashboards show the resulting days and months; they are not the clock-in surface.",
            vi: "Nhân viên chấm công vào từ màn hình Home của ứng dụng di động; thao tác tạo một bản ghi chấm công cố định với thời gian, vị trí GPS và ngữ cảnh thiết bị. Dịch vụ chấm công ra đã có trong nền tảng, nhưng màn hình di động hiện chỉ mở chức năng vào, nên thiếu giờ ra sẽ do quản lý xử lý hoặc tạo yêu cầu chấm công. Bảng trên web hiển thị ngày và tháng kết quả; đó không phải nơi chấm công.",
            es: "Los empleados se registran desde la pantalla de inicio de la aplicación móvil; la acción crea un registro de asistencia permanente con la hora, la posición GPS y el contexto del dispositivo. El servicio de salida existe en la plataforma, pero la pantalla del móvil actualmente solo muestra la entrada, por lo que una salida faltante se convierte en un seguimiento del gerente o una solicitud de asistencia. Los paneles web muestran los días y meses resultantes; no son la superficie de entrada.",
            fr: "Les employés s'enregistrent à partir de l'écran d'accueil de l'application mobile; l'action crée un enregistrement de présence permanent avec l'heure, la position GPS et le contexte de l'appareil. Le service de check-out existe dans la plate-forme, mais l'écran mobile expose actuellement l'enregistrement seulement, de sorte qu'un check-out manquant devient un suivi de gestionnaire ou une demande de présence. Les tableaux de bord Web indiquent les jours et les mois qui en résultent; ils ne sont pas la surface de l'horloge.",
            id: "Karyawan check in dari layar Rumah Aplikasi Mobile; aksi menciptakan catatan kehadiran permanen dengan waktu, posisi GPS, dan konteks perangkat. Layanan check-out ada di platform, tetapi layar seluler saat ini mengekspos -hanya dalam, sehingga check-out hilang menjadi manajer mengikuti-up atau permintaan kehadiran. Dasbor web menunjukkan hari dan bulan yang dihasilkan; mereka bukan jam - di permukaan."
          }
        }
      ]
    },
    {
      slug: "check-in-gps-shift",
      question: {
        en: "Does check-in require GPS or a scheduled shift?",
        vi: "Chấm công có cần GPS hoặc ca đã lên lịch không?",
        es: "¿El check-in requiere GPS o un turno programado?",
        fr: "L'enregistrement nécessite-t-il un GPS ou un quart de travail prévu?",
        id: "Apakah check-in membutuhkan GPS atau pergeseran dijadwalkan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "It depends on the branch's attendance configuration. When the geofence is enforced, a missing position fails with a location-required message, and a point outside the allowed radius fails with an outside-area message; a matching WiFi SSID can satisfy the same rule. Mobile check-in does not require a scheduled shift, so an employee without a roster row can still clock in. The web simulator uses stricter defaults and does require a shift.",
            vi: "Tùy cấu hình chấm công của chi nhánh. Khi hàng rào địa lý được bật, thiếu vị trí sẽ báo cần vị trí, và điểm ngoài bán kính cho phép sẽ báo ngoài khu vực; SSID WiFi khớp có thể thỏa cùng quy tắc. Chấm công di động không bắt buộc có ca đã lên lịch, nên nhân viên chưa có dòng lịch vẫn chấm được. Bộ mô phỏng trên web dùng mặc định chặt hơn và có yêu cầu ca.",
            es: "Depende de la configuración de asistencia de la sucursal. Cuando se aplica la geocerca, una posición faltante falla con un mensaje de ubicación requerida y un punto fuera del radio permitido falla con un mensaje de área exterior; un SSID WiFi coincidente puede satisfacer la misma regla. El registro móvil no requiere un turno programado, por lo que un empleado sin una fila en la lista aún puede registrar su entrada. El simulador web utiliza valores predeterminados más estrictos y requiere un turno.",
            fr: "Cela dépend de la configuration de la présence de la succursale. Lorsque la géofence est appliquée, une position manquante échoue avec un message requis par l'emplacement, et un point à l'extérieur du rayon autorisé échoue avec un message de zone extérieure; un SSID WiFi correspondant peut satisfaire à la même règle. L'enregistrement mobile n'exige pas un quart de travail prévu, de sorte qu'un employé sans ligne de liste peut toujours s'enregistrer. Le simulateur web utilise des valeurs par défaut plus strictes et nécessite un changement.",
            id: "Itu tergantung pada konfigurasi kehadiran cabang. Ketika geofence dipaksa, posisi yang hilang gagal dengan sebuah pesan yang diperlukan, dan sebuah titik di luar radius yang diperbolehkan gagal dengan pesan area luar; sebuah WiFi SSID yang cocok dapat memenuhi aturan yang sama. Mobile check-in tidak memerlukan jadwal jaga, jadi karyawan tanpa daftar baris masih bisa masuk. Simulator web menggunakan stricter default dan memerlukan sebuah shift."
          }
        }
      ]
    },
    {
      slug: "configure-geofence",
      question: {
        en: "What is a geofence, and how do I configure it?",
        vi: "Hàng rào địa lý là gì và làm sao cấu hình?",
        es: "¿Qué es una geocerca y cómo la configuro?",
        fr: "Qu'est-ce qu'une géofence, et comment la configurer ?",
        id: "Apa itu geofence, dan bagaimana cara mengkonfigurasinya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "A geofence is a latitude, longitude, and allowed radius attached to a branch's attendance configuration; a check-in must be inside it or match the configured WiFi network. Open Attendance Configs, choose the branch, and set the coordinates, radius, WiFi option, and resolution strategy. The config log keeps a history of changes, which matters when an employee disputes a rejected check-in. Without a config, the branch has no geofence to enforce.",
            vi: "Hàng rào địa lý là vĩ độ, kinh độ và bán kính cho phép gắn với cấu hình chấm công của chi nhánh; lần chấm công phải nằm trong đó hoặc khớp mạng WiFi đã cấu hình. Mở Cấu hình chấm công, chọn chi nhánh, rồi đặt tọa độ, bán kính, tùy chọn WiFi và chiến lược phân giải. Nhật ký cấu hình giữ lịch sử thay đổi, rất quan trọng khi nhân viên khiếu nại một lần chấm bị từ chối. Không có cấu hình thì chi nhánh không có hàng rào để thực thi.",
            es: "Una geocerca es una latitud, longitud y radio permitido adjuntos a la configuración de asistencia de una sucursal; un check-in debe estar dentro del mismo o coincidir con la red WiFi configurada. Abra Configuraciones de asistencia, elija la sucursal y establezca las coordenadas, el radio, la opción de WiFi y la estrategia de resolución. El registro de configuración mantiene un historial de cambios, lo cual es importante cuando un empleado impugna un check-in rechazado. Sin una configuración, la sucursal no tiene una geocerca que aplicar.",
            fr: "Une géofence est une latitude, longitude et un rayon autorisé rattaché à la configuration de présence d'une branche; un enregistrement doit être à l'intérieur ou correspondre au réseau WiFi configuré. Ouvrez les Configs d'Assistance, choisissez la branche et définissez les coordonnées, le rayon, l'option WiFi et la stratégie de résolution. Le journal de configuration conserve un historique des changements, ce qui importe lorsqu'un employé conteste un enregistrement rejeté. Sans config, la branche n'a pas de géofence à imposer.",
            id: "Geopence adalah garis lintang, bujur, dan radius yang diizinkan melekat pada konfigurasi kehadiran cabang; check-in harus ada di dalamnya atau cocok dengan jaringan WiFi yang dikonfigurasi. Buka Perhatian Keraguan, pilih cabang, dan atur koordinat, radius, pilihan WiFi, dan strategi resolusi. Catatan konfigurasi menyimpan sejarah perubahan, yang penting ketika karyawan sengketa check-in ditolak. Tanpa konfig, cabang tidak memiliki geofence untuk menegakkan."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Attendance Configs", vi: "Mở Cấu hình chấm công" }, path: "company_attendance_configs_path" }
          ]
        }
      ]
    },
    {
      slug: "attendance-calculations",
      question: {
        en: "How are late, overtime, half-day, absent, and missing-checkout calculated?",
        vi: "Đi muộn, tăng ca, nửa ngày, vắng và thiếu giờ ra được tính thế nào?",
        es: "¿Cómo se calculan los retrasos, las horas extra, las medias jornadas, las ausencias y las salidas faltantes?",
        fr: "Comment sont calculés les retards, les heures supplémentaires, la demi-journée, les absences et les absences?",
        id: "Bagaimana akhir, lembur, setengah hari, absen, dan hilang dalam perhitungan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The daily attendance process pairs attendance records into work segments, deducts breaks according to the branch strategy, and compares the net minutes with the scheduled shift. It stores late minutes, overtime minutes, and a status such as present, late, half day, absent, or missing checkout. A segment with an unmatched check-in is flagged for review rather than guessed. Night shifts crossing midnight are not fully modelled yet, so keep a crossover shift's check-ins on one calendar day or resolve them manually.",
            vi: "Quy trình chấm công hằng ngày ghép các bản ghi chấm công thành đoạn làm việc, trừ giờ nghỉ theo chiến lược của chi nhánh, rồi so số phút thực với ca đã lên lịch. Hệ thống lưu số phút đi muộn, tăng ca và trạng thái như có mặt, đi muộn, nửa ngày, vắng hoặc thiếu giờ ra. Đoạn có lần vào không khớp giờ ra sẽ bị đánh dấu để xem lại thay vì đoán. Ca qua nửa đêm chưa được mô hình hóa đầy đủ, nên hãy giữ các lần chấm của ca đó trong một ngày lịch hoặc xử lý tay.",
            es: "El proceso de asistencia diaria empareja los registros de asistencia en segmentos de trabajo, deduce los descansos según la estrategia de la sucursal y compara los minutos netos con el turno programado. Almacena minutos de retraso, minutos de horas extra y un estado como presente, tarde, medio día, ausente o faltante de pago. Un segmento con un check-in no coincidente se marca para revisión en lugar de adivinarse. Los turnos de noche que cruzan la medianoche aún no están completamente modelados, por lo tanto, mantenga los registros de un turno cruzado en un día calendario o resuélvalos manualmente.",
            fr: "Le processus d'assiduité quotidien couple les dossiers d'assiduité dans les segments de travail, déduit les pauses selon la stratégie de la direction générale, et compare les minutes nettes avec le poste prévu. Il stocke les minutes tardives, les heures supplémentaires et un statut tel que présent, tard, demi-journée, absent ou manquant de caisse. Un segment avec un enregistrement non assorti est signalé pour examen plutôt que de deviner. Les quarts de nuit qui traversent minuit ne sont pas encore entièrement modélisés, donc gardez les enregistrements d'un quart de nuit le jour civil ou résolvez-les manuellement.",
            id: "Proses penerimaan harian pasangan kehadiran mencatat ke dalam segmen kerja, menghentikan istirahat sesuai dengan strategi cabang, dan membandingkan menit bersih dengan pergeseran yang dijadwalkan. Ini menyimpan terlambat menit, lembur menit, dan status seperti hadir, akhir, setengah hari, absen, atau hilang checkout. Sebuah segmen dengan check-in yang tidak cocok ditandai untuk ulasan daripada menebak. shift malam melintasi tengah malam tidak sepenuhnya dimodifikasi belum, jadi menjaga pergeseran persimpangan apos; s cek-in pada satu hari kalender atau menyelesaikan mereka secara manual."
          }
        }
      ]
    },
    {
      slug: "attendance-requests",
      question: {
        en: "What are attendance requests, and who approves them?",
        vi: "Yêu cầu chấm công là gì và ai duyệt?",
        es: "¿Qué son las solicitudes de asistencia y quién las aprueba?",
        fr: "Quelles sont les demandes de présence et qui les approuve?",
        id: "Apa permintaan kehadiran, dan siapa yang menyetujuinya?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "An attendance request is a manual correction: an employee states the date, check-in, check-out, and reason when the clock did not capture the day correctly. A manager or administrator with attendance permission reviews it; approving creates or updates the attendance day, and rejecting leaves the original record alone. The request keeps the requester, reason, and decision, so the correction is auditable. Employees can file one from the mobile Requests screen.",
            vi: "Yêu cầu chấm công là chỉnh sửa thủ công: nhân viên nêu ngày, giờ vào, giờ ra và lý do khi đồng hồ không ghi đúng ngày đó. Quản lý hoặc quản trị viên có quyền chấm công xem xét; duyệt sẽ tạo hoặc cập nhật ngày chấm công, từ chối sẽ giữ nguyên bản ghi gốc. Yêu cầu lưu người gửi, lý do và quyết định, nên việc sửa có thể kiểm tra. Nhân viên có thể gửi từ màn hình Yêu cầu trên di động.",
            es: "Una solicitud de asistencia es una corrección manual: un empleado indica la fecha, el check-in, el check-out y el motivo por el cual el reloj no capturó el día correctamente. Un gerente o administrador con permiso de asistencia lo revisa; aprobar crea o actualiza el día de asistencia y rechazar deja el registro original intacto. La solicitud mantiene al solicitante, el motivo y la decisión, por lo que la corrección es auditable. Los empleados pueden presentar una desde la pantalla de Solicitudes del móvil.",
            fr: "Une demande de présence est une correction manuelle : un employé indique la date, l'enregistrement, le départ et la raison pour lesquelles l'horloge n'a pas saisi correctement la journée. Un gestionnaire ou un administrateur ayant la permission de participer l'examine; l'approbation crée ou met à jour la journée de présence et le rejet laisse le dossier original seul. La demande conserve le demandeur, la raison et la décision, de sorte que la correction est vérifiable. Les employés peuvent en déposer un à partir de l'écran Demandes mobiles.",
            id: "Permintaan kehadiran adalah koreksi manual: seorang karyawan menyatakan tanggal, check-in, check-out, dan alasan ketika jam tidak menangkap hari dengan benar. Seorang manajer atau administrator dengan kehadiran memberikan review; menyetujui pembuatan atau update hari kehadiran, dan menolak meninggalkan catatan asli saja. Permintaan terus permintaan, alasan, dan keputusan, sehingga koreksi adalah audit. Karyawan dapat mengajukan satu dari layar permintaan mobile."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Attendance Requests", vi: "Mở Yêu cầu chấm công" }, path: "company_attendance_requests_path" }
          ]
        }
      ]
    },
    {
      slug: "paid-leave-tracking",
      question: {
        en: "How is paid leave tracked?",
        vi: "Nghỉ phép có lương được theo dõi thế nào?",
        es: "¿Cómo se realiza el seguimiento de las vacaciones remuneradas?",
        fr: "Comment les congés payés sont-ils suivis?",
        id: "Bagaimana cuti dibayar dilacak?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Each employee has a yearly leave balance with entitled days, and leave requests store the type, status, date range, and number of days. Approved leave is excluded from the on-duty roster, and the employee's mobile Home shows the remaining balance and pending days. The balance and request rows are real records; they are not derived from attendance hours. A leave request workflow for employees to file and managers to approve from the app is still a follow-up.",
            vi: "Mỗi nhân viên có số ngày phép năm với số ngày được hưởng, và các yêu cầu nghỉ lưu loại, trạng thái, khoảng ngày và số ngày. Nghỉ đã duyệt được loại khỏi danh sách đang trực, và Home trên di động của nhân viên hiện số ngày còn lại cùng số ngày đang chờ. Số dư và các dòng yêu cầu là bản ghi thật, không được suy ra từ giờ chấm công. Quy trình để nhân viên gửi và quản lý duyệt nghỉ ngay trong ứng dụng vẫn là việc tiếp theo.",
            es: "Cada empleado tiene un saldo de licencia anual con los días a los que tiene derecho y las solicitudes de licencia almacenan el tipo, el estado, el rango de fechas y la cantidad de días. Las licencias aprobadas se excluyen de la lista de turnos y la casa móvil del empleado muestra el saldo restante y los días pendientes. Las filas de saldo y solicitud son registros reales; no se derivan de horas de asistencia. Un flujo de trabajo de solicitud de licencia para que los empleados lo presenten y los gerentes lo aprueben desde la aplicación sigue siendo un seguimiento.",
            fr: "Chaque employé a un solde de congé annuel avec les jours admissibles, et les demandes de congé stockent le type, le statut, la date et le nombre de jours. Le congé approuvé est exclu de la liste de travail, et le domicile mobile de l'employé indique le solde et les jours en attente. Les lignes de solde et de requête sont des enregistrements réels; elles ne sont pas dérivées des heures de présence. Un processus de demande de congé pour les employés à déposer et les gestionnaires à approuver de l'application est toujours un suivi.",
            id: "Setiap karyawan memiliki tahunan meninggalkan keseimbangan dengan hari-hari berhak, dan meninggalkan permintaan untuk menyimpan tipe, status, jangkauan tanggal, dan jumlah hari. Cuti yang sudah ditetapkan dikeluarkan dari daftar tugas, dan Rumah Mobile karyawan menunjukkan keseimbangan dan hari-hari yang tersisa. Keseimbangan dan permohonan baris adalah catatan nyata; mereka tidak berasal dari jam kehadiran. Permintaan cuti untuk karyawan untuk file dan manajer untuk menyetujui dari aplikasi masih merupakan follow- up."
          }
        }
      ]
    },
    {
      slug: "request-leave-app",
      status: "planned",
      question: {
        en: "Can employees request leave in the app?",
        vi: "Nhân viên có thể xin nghỉ phép trong ứng dụng không?",
        es: "¿Pueden los empleados solicitar vacaciones en la aplicación?",
        fr: "Les employés peuvent-ils demander un congé dans l'application?",
        id: "Dapatkah karyawan meminta cuti dalam aplikasi?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Not through a leave form yet. Employees can see their paid-leave balance and pending days on mobile, and the underlying leave records exist, but there is no screen to file a new leave request or an approval inbox for managers. Until that ships, handle leave requests through your normal HR channel and keep the balance data aligned. The leave request workflow is tracked in the backlog.",
            vi: "Chưa có biểu mẫu xin nghỉ. Nhân viên xem được số ngày phép còn lại và số ngày đang chờ trên di động, và các bản ghi nghỉ phép đã tồn tại, nhưng chưa có màn hình gửi yêu cầu nghỉ mới hay hộp thư duyệt cho quản lý. Trong thời gian đó, hãy xử lý yêu cầu nghỉ qua kênh nhân sự thông thường và giữ dữ liệu số dư khớp. Quy trình xin nghỉ đang được ghi trong backlog.",
            es: "Todavía no a través de un formulario de licencia. Los empleados pueden ver su saldo de licencia paga y los días pendientes en el móvil, y los registros de licencia subyacentes existen, pero no hay una pantalla para presentar una nueva solicitud de licencia o una bandeja de entrada de aprobación para los gerentes. Hasta que se envíe, maneje las solicitudes de licencia a través de su canal normal de Recursos Humanos y mantenga alineados los datos del saldo. El flujo de trabajo de solicitud de licencia se rastrea en el trabajo pendiente.",
            fr: "Pas encore dans un formulaire de congé. Les employés peuvent voir leur solde de congé payé et les jours en attente sur mobile, et les dossiers de congé sous-jacents existent, mais il n'y a pas d'écran pour déposer une nouvelle demande de congé ou une boîte de réception d'approbation pour les gestionnaires. Jusqu'à ce que les navires, gérer les demandes de congé par votre canal HR normal et garder les données de balance alignée. Le processus de demande de congé est suivi dans l'arriéré.",
            id: "Tidak melalui formulir cuti belum. Karyawan dapat melihat paid- meninggalkan keseimbangan dan menunda hari-hari pada ponsel, dan yang mendasari meninggalkan catatan ada, tetapi tidak ada layar untuk mengajukan permintaan cuti baru atau sebuah inbox persetujuan bagi manajer. Sampai kapal itu, menangani permintaan cuti melalui saluran HR normalmu dan menjaga keseimbangan data tetap selaras. Operan permintaan cuti dilacak di backlog."
          }
        }
      ]
    },
    {
      slug: "employee-see-attendance",
      question: {
        en: "Where do employees see their own attendance?",
        vi: "Nhân viên xem chấm công của mình ở đâu?",
        es: "¿Dónde ven los empleados su propia asistencia?",
        fr: "Où les employés voient-ils leur propre présence?",
        id: "Dimana karyawan melihat kehadiran mereka sendiri?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "On web, use My Profile → Attendance to open the employee's own attendance month and daily rows. On mobile, the Attendance tab shows the same month summary and daily rows read-only, with month navigation. Payroll is a separate surface behind a password gate. Managers see the company-wide Attendance Days and Attendance Months lists, which include every employee they are allowed to read.",
            vi: "Trên web, dùng My Profile → Attendance để mở tháng chấm công và các dòng ngày của chính nhân viên. Trên di động, tab Attendance hiển thị cùng tóm tắt tháng và dòng ngày ở chế độ chỉ đọc, có chuyển tháng. Bảng lương là bề mặt riêng sau cổng mật khẩu. Quản lý thấy danh sách Ngày chấm công và Tháng chấm công toàn công ty, gồm mọi nhân viên họ được phép xem.",
            es: "En la web, utilice Mi perfil → Asistencia para abrir el mes de asistencia y las filas diarias del propio empleado. En dispositivos móviles, la pestaña Asistencia muestra el mismo resumen del mes y filas diarias de solo lectura, con navegación mensual. La nómina es una superficie separada detrás de una puerta con contraseña. Los gerentes ven las listas de Días de asistencia y Meses de asistencia de toda la empresa, que incluyen a todos los empleados que pueden leer.",
            fr: "Sur le Web, utilisez Mon profil → Participation pour ouvrir les lignes mensuelles et quotidiennes de l'employé. Sur mobile, l'onglet Présence affiche le même mois résumé et lignes quotidiennes en lecture seule, avec navigation mensuelle. Payroll est une surface séparée derrière une porte de mot de passe. Les gestionnaires consultent les listes des jours de présence et des mois de présence à l'échelle de l'entreprise, qui comprennent tous les employés qu'ils sont autorisés à lire.",
            id: "Di web, gunakan Profil saya Attendance untuk membuka kehadiran karyawan bulan dan harian. Pada ponsel, tab Attendance menunjukkan ringkasan bulan yang sama dan baris harian hanya baca-saja, dengan navigasi bulan. Payroll adalah permukaan terpisah di balik gerbang sandi. Manajer melihat perusahaan-seluruh Hari Attendance dan Pendamping Bulan daftar, yang termasuk setiap karyawan mereka diperbolehkan untuk membaca."
          }
        }
      ]
    },
    {
      slug: "attendance-month-stale",
      status: "planned",
      question: {
        en: "Why is my attendance month out of date?",
        vi: "Vì sao tháng chấm công của tôi bị cũ?",
        es: "¿Por qué mi mes de asistencia está desactualizado?",
        fr: "Pourquoi mon mois de fréquentation est-il dépassé ?",
        id: "Mengapa kehadiran saya bulan dari tanggal?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Attendance months are summaries of attendance days, and the production scheduled refresh is still a gap: days can be processed, but the monthly totals are not guaranteed to be rebuilt by a nightly refresh. A new check-in or an approved request may therefore show on the day before the month catches up. The platform can be re-run to process the month, but there is no self-service refresh button. The scheduled sync is tracked in the backlog.",
            vi: "Tháng chấm công là bản tổng hợp của các ngày chấm công, và việc làm mới theo lịch trong môi trường thật vẫn còn thiếu: ngày có thể được xử lý, nhưng tổng tháng chưa chắc được xây lại bởi lần làm mới hằng đêm. Vì vậy một lần chấm mới hoặc yêu cầu đã duyệt có thể hiện ở ngày trước khi tháng cập nhật. Nền tảng có thể chạy lại để xử lý tháng, nhưng chưa có nút tự làm mới. Việc đồng bộ theo lịch đang được ghi trong backlog.",
            es: "Los meses de asistencia son resúmenes de los días de asistencia y la actualización programada de producción todavía es un intervalo: se pueden procesar los días, pero no se garantiza que los totales mensuales se reconstruyan mediante una actualización nocturna. Por lo tanto, es posible que se muestre un nuevo check-in o una solicitud aprobada el día antes de que se ponga al día el mes. La plataforma se puede volver a ejecutar para procesar el mes, pero no hay un botón de actualización de autoservicio. La sincronización programada se rastrea en el trabajo pendiente.",
            fr: "Les mois d'assiduité sont des résumés des jours d'assiduité, et la production programmée de rafraîchissement reste un vide : les jours peuvent être traités, mais les totaux mensuels ne sont pas garantis pour être reconstruits par un rafraîchissement nocturne. Un nouveau check-in ou une demande approuvée peut donc apparaître le jour précédant le mois de rattrapage. La plate-forme peut être ré-exécutée pour traiter le mois, mais il n'y a pas de bouton de rafraîchissement en libre-service. La synchronisation prévue est suivie dans l'arriéré.",
            id: "Bulan-bulan kehadiran adalah ringkasan dari hari-hari kehadiran, dan penyegaran yang dijadwalkan produksi masih merupakan kesenjangan: hari-hari dapat diproses, tetapi total bulanan tidak dijamin untuk dibangun kembali oleh penyegaran malam. Check-in baru atau permintaan yang disetujui Oleh karena itu mungkin menunjukkan pada hari sebelum bulan penangkapan. Platform dapat dijalankan ulang untuk memproses bulan, tetapi tidak ada tombol penyegaran layanan diri. Sinkronisasi dijadwalkan dilacak di backlog."
          }
        }
      ]
    },
    {
      slug: "mobile-checkout-missing",
      status: "planned",
      question: {
        en: "Can employees check out on mobile?",
        vi: "Nhân viên có thể chấm công ra trên di động không?",
        es: "¿Pueden los empleados realizar el pago desde el móvil?",
        fr: "Les employés peuvent-ils vérifier sur mobile?",
        id: "Bisakah karyawan memeriksa ponsel?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Not yet. The mobile Home exposes check-in, but it does not expose check-out or a break action, even though the platform has a check-out service. A missing check-out therefore becomes an attendance request or a manager correction. This is a mobile parity gap, not a deliberate policy; it is tracked in the backlog alongside the attendance month refresh.",
            vi: "Chưa hỗ trợ. Home trên di động có chấm công vào nhưng chưa có chấm công ra hay nghỉ giữa ca, dù nền tảng đã có dịch vụ chấm công ra. Vì vậy thiếu giờ ra sẽ thành yêu cầu chấm công hoặc quản lý sửa tay. Đây là khoảng trống đồng bộ di động, không phải chính sách có chủ đích; đang được ghi trong backlog cùng việc làm mới tháng chấm công.",
            es: "Todavía no. La Casa Móvil expone el check-in, pero no expone el check-out o una acción de pausa, aunque la plataforma tenga un servicio de check-out. Por lo tanto, una salida faltante se convierte en una solicitud de asistencia o una corrección del gerente. Se trata de una brecha de paridad móvil, no de una política deliberada; se realiza un seguimiento en el trabajo pendiente junto con la actualización del mes de asistencia.",
            fr: "Pas encore. Le mobile Home expose le check-in, mais il n'expose pas le check-out ou une action de pause, même si la plate-forme a un service de check-out. Un départ manquant devient donc une demande de présence ou une correction du gestionnaire. Il s'agit d'un écart de parité mobile, et non d'une politique délibérée; il est suivi dans l'arriéré en même temps que le mois de la fréquentation.",
            id: "Belum. Rumah Mobile mengekspos check-in, tetapi tidak mengekspos check-out atau tindakan istirahat, meskipun platform memiliki layanan check-out. Check-out yang hilang oleh karena itu menjadi permintaan kehadiran atau koreksi manajer. Ini adalah kesenjangan parity bergerak, bukan kebijakan yang disengaja; ini dilacak dalam backlog bersama penyegaran kehadiran bulan."
          }
        }
      ]
    }
  ]
}
