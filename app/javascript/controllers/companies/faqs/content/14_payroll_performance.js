export default {
  key: "payroll_performance",
  icon: "payments",
  title: {
    en: "Payroll & performance",
    es: "Nómina y desempeño",
    fr: "Rémunération et rendement",
    id: "Payroll & kinerja",
    vi: "Bảng lương & hiệu suất"
  },
  questions: [
    {
      slug: "payroll-calculator-or-record",
      question: {
        en: "Is the app a payroll calculator or a payroll record?",
        es: "¿La aplicación es una calculadora de nómina o un registro de nómina?",
        fr: "L'application est-elle une calculatrice de paye ou un dossier de paye?",
        id: "Apakah aplikasi kalkulator gaji atau catatan gaji?",
        vi: "Ứng dụng là công cụ tính lương hay nơi lưu bảng lương?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The intended design is a payroll record: the app exposes attendance and salary inputs, stores the finished figures, and lets you review, approve, and pay them. Today a draft generator also derives amounts from salary, allowance, overtime, and configured rates, which is a temporary convenience rather than a full payroll engine. The app does not file taxes or maintain jurisdiction-specific payroll law. The documented direction is client-calculated results stored back into the app.",
            es: "El diseño previsto es un registro de nómina: la aplicación expone los ingresos de asistencia y salario, almacena las cifras terminadas y le permite revisarlas, aprobarlas y pagarlas. Hoy en día, un generador de giros también obtiene montos de salarios, asignaciones, horas extras y tarifas configuradas, lo cual es una conveniencia temporal en lugar de un motor de nómina completo. La aplicación no declara impuestos ni mantiene leyes de nómina específicas de la jurisdicción. La dirección documentada son los resultados calculados por el cliente y almacenados en la aplicación.",
            fr: "La conception prévue est un dossier de paie: l'application expose la présence et les intrants salariaux, stocke les chiffres finis, et vous permet d'examiner, d'approuver et de les payer. Aujourd'hui, un générateur d'ébauches tire également des montants du salaire, de l'indemnité, des heures supplémentaires et des taux configurés, ce qui est une commodité temporaire plutôt qu'un moteur de paye complet. L'application ne produit pas d'impôts et ne maintient pas de loi sur la paie propre à une juridiction. La direction documentée est les résultats calculés par le client stockés dans l'application.",
            id: "Rancangan yang dimaksudkan adalah catatan gaji: aplikasi menampilkan kehadiran dan masukan gaji, menyimpan angka-angka selesai, dan memungkinkan Anda mengulas, menyetujui, dan membayarnya. Hari ini generator draft juga menghasilkan jumlah dari gaji, tunjangan, lembur, dan tingkat konfigurasi, yang merupakan kenyamanan sementara daripada mesin gaji penuh. Aplikasi ini tidak mengajukan pajak atau mempertahankan yurisdiksi - hukum gaji spesifik. Arah terdokumentasi adalah hasil yang dikalkulasi klien disimpan kembali ke dalam aplikasi.",
            vi: "Thiết kế dự kiến là nơi lưu bảng lương: ứng dụng cung cấp dữ liệu chấm công và lương đầu vào, lưu kết quả cuối cùng, và cho phép xem, duyệt và chi trả. Hiện một bộ tạo bản nháp cũng tính số tiền từ lương, phụ cấp, tăng ca và mức cấu hình, đây là tiện ích tạm thời chứ không phải công cụ tính lương đầy đủ. Ứng dụng không khai thuế hay duy trì luật lương riêng từng khu vực. Hướng đã ghi là khách hàng tự tính rồi lưu kết quả vào ứng dụng."
          }
        }
      ]
    },
    {
      slug: "generate-payroll-month",
      question: {
        en: "How do I generate a payroll month?",
        es: "¿Cómo genero un mes de nómina?",
        fr: "Comment puis-je générer un mois de paie?",
        id: "Bagaimana saya menghasilkan bulan gaji?",
        vi: "Làm sao tạo bảng lương cho một tháng?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Payroll Data, choose the month, and select Generate. The app reads the month's attendance summaries, the employees selected in Payroll Config, and each employee's salary and allowance, then creates or updates one draft payroll per employee and month. Existing rows are updated rather than duplicated. Review the drafts before changing their status; a month with no attendance summary produces no rows.",
            es: "Abra Datos de nómina, elija el mes y seleccione Generar. La aplicación lee los resúmenes de asistencia del mes, los empleados seleccionados en Payroll Config y el salario y asignación de cada empleado, luego crea o actualiza un borrador de nómina por empleado y mes. Las filas existentes se actualizan en lugar de duplicarse. Revisar los borradores antes de cambiar su estado; un mes sin resumen de asistencia no produce filas.",
            fr: "Ouvrez les données de la paie, choisissez le mois et sélectionnez Générer. L'application lit les résumés de présence du mois, les employés sélectionnés dans la Config de paie, et le salaire et l'indemnité de chaque employé, puis crée ou met à jour une ébauche de paie par employé et par mois. Les lignes existantes sont mises à jour plutôt que dupliquées. Examiner les ébauches avant de modifier leur statut; un mois sans résumé de la fréquentation ne produit aucune rangée.",
            id: "Buka Data Payroll, pilih bulan, dan pilih Hasilkan. Aplikasi ini membaca ringkasan kehadiran bulan ini, karyawan yang dipilih dalam Payroll Config, dan gaji setiap karyawan dan tunjangan, kemudian menciptakan atau memperbarui satu gaji rancangan per karyawan dan bulan. Baris yang ada diperbarui daripada duplikasi. Tinjau draf sebelum mengubah status mereka; satu bulan tanpa ringkasan kehadiran menghasilkan baris tidak.",
            vi: "Mở Dữ liệu bảng lương, chọn tháng và bấm Tạo. Ứng dụng đọc bản tổng hợp chấm công của tháng, nhân viên được chọn trong Cấu hình bảng lương, cùng lương và phụ cấp của từng người, rồi tạo hoặc cập nhật một bản nháp cho mỗi nhân viên và tháng. Dòng đã có sẽ được cập nhật chứ không nhân bản. Hãy xem bản nháp trước khi đổi trạng thái; tháng không có bản tổng hợp chấm công sẽ không tạo dòng nào."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Payroll Data", vi: "Mở Dữ liệu bảng lương" }, path: "company_payroll_path" }
          ]
        }
      ]
    },
    {
      slug: "payroll-statuses",
      question: {
        en: "What do draft, approved, and paid mean?",
        es: "¿Qué significa borrador, aprobado y pagado?",
        fr: "Que signifie rédiger, approuver et payer?",
        id: "Apa artinya rancangan, disetujui, dan dibayar?",
        vi: "Nháp, đã duyệt và đã trả có ý nghĩa gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Draft is the working state: the figures can still change and the row is not committed. Approved means a reviewer accepted the figures for payment, and paid means the money was disbursed and the row is history. The status change is explicit; generating again does not silently mark a month approved or paid. Approved and paid rows should be treated as frozen, which is why the current editor only permits status and notes.",
            es: "El borrador es el estado de trabajo: las cifras aún pueden cambiar y la fila no está confirmada. Aprobado significa que un revisor aceptó las cifras para el pago y pagado significa que el dinero se desembolsó y la fila es historia. El cambio de estatus es explícito; volver a generar no marca silenciosamente un mes aprobado o pagado. Las filas aprobadas y pagadas deben tratarse como congeladas, razón por la cual el editor actual solo permite estados y notas.",
            fr: "Le projet est l'état de travail: les chiffres peuvent encore changer et la ligne n'est pas engagée. Approuvé signifie qu'un évaluateur a accepté les chiffres pour le paiement, et payé signifie que l'argent a été déboursé et la rangée est historique. Le changement de statut est explicite; la génération ne marque pas silencieusement un mois approuvé ou payé. Les lignes approuvées et payées doivent être traitées comme gelées, c'est pourquoi l'éditeur actuel ne permet que le statut et les notes.",
            id: "Draft adalah kondisi kerja: angka-angka masih dapat berubah dan deretan tidak berkomitmen. Disetujui berarti peninjau menerima angka untuk pembayaran, dan dibayar berarti uang itu dibubarkan dan baris adalah sejarah. Perubahan status adalah eksplisit; menghasilkan lagi tidak diam-diam menandai sebulan disetujui atau dibayar. Disetujui dan dibayar baris harus diperlakukan sebagai beku, itulah sebabnya editor saat ini hanya mengizinkan status dan catatan.",
            vi: "Nháp là trạng thái làm việc: số liệu còn có thể đổi và dòng chưa được chốt. Đã duyệt nghĩa là người xem đã chấp nhận số liệu để chi trả, còn đã trả nghĩa là tiền đã được chi và dòng đã thành lịch sử. Việc đổi trạng thái là rõ ràng; tạo lại không âm thầm đánh dấu tháng đã duyệt hay đã trả. Dòng đã duyệt và đã trả nên được coi là đóng băng, vì vậy trình sửa hiện tại chỉ cho đổi trạng thái và ghi chú."
          }
        }
      ]
    },
    {
      slug: "edit-payroll-amounts",
      status: "planned",
      question: {
        en: "Can I edit payroll amounts?",
        es: "¿Puedo editar los montos de la nómina?",
        fr: "Puis-je modifier les montants de la paie?",
        id: "Dapatkah saya mengedit jumlah gaji?",
        vi: "Có thể sửa số tiền bảng lương không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Not from the web editor today. The payroll row exposes status and notes; the money fields are produced by the generator and the editor does not accept them. That is a gap for teams that calculate payroll outside the app and need to post the finished figures back. The intake path for client-calculated amounts, draft-only editing, and an audit trail is tracked in the Payroll backlog section.",
            es: "No del editor web de hoy. La fila de nómina expone el estado y las notas; los campos de dinero son producidos por el generador y el editor no los acepta. Esa es una brecha para los equipos que calculan la nómina fuera de la aplicación y necesitan publicar las cifras finales. La ruta de ingreso para los montos calculados por el cliente, la edición de solo borradores y un registro de auditoría se rastrea en la sección Trabajo pendiente de nómina.",
            fr: "Pas de l'éditeur web aujourd'hui. La ligne de paie expose l'état et les notes; les champs d'argent sont produits par le générateur et l'éditeur ne les accepte pas. C'est une lacune pour les équipes qui calculent la masse salariale en dehors de l'application et doivent afficher les chiffres terminés. Le cheminement d'admission pour les montants calculés par le client, l'édition préliminaire et une piste de vérification sont suivis dans la section sur l'arriéré de paye.",
            id: "Bukan dari editor web hari ini. Baris gaji mengekspos status dan catatan; bidang uang dihasilkan oleh generator dan editor tidak menerimanya. Itu adalah kesenjangan bagi tim yang menghitung gaji di luar aplikasi dan perlu untuk posting angka selesai kembali. Jalur asupan bagi klien-dihitung jumlah, draft-hanya penyuntingan, dan jejak audit dilacak dalam bagian backlog Payroll.",
            vi: "Hiện chưa sửa được từ trình sửa trên web. Dòng bảng lương chỉ mở trạng thái và ghi chú; các trường tiền do bộ tạo sinh ra và trình sửa không nhận. Đây là khoảng trống cho nhóm tính lương ngoài ứng dụng và cần nhập kết quả cuối vào. Đường nhập số tiền do khách tính, chỉ sửa khi còn nháp và nhật ký thay đổi đang được ghi trong mục Bảng lương của backlog."
          }
        }
      ]
    },
    {
      slug: "who-sees-payroll",
      question: {
        en: "Who can see payroll, and why does mobile ask for a password?",
        es: "¿Quién puede ver la nómina y por qué el móvil solicita una contraseña?",
        fr: "Qui peut voir la paie, et pourquoi mobile demande-t-il un mot de passe?",
        id: "Siapa yang bisa melihat gaji, dan mengapa ponsel meminta password?",
        vi: "Ai xem được bảng lương và vì sao di động hỏi mật khẩu?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Payroll access follows the normal payroll permission: the employee can see their own record through My Profile → Payroll, and managers or administrators need the payroll policy for the company-wide list. Mobile adds a password gate before showing the employee's own payroll, and the unlock lasts five minutes per company. The gate protects salary figures on a shared or unlocked phone; it does not replace the server-side permission check.",
            es: "El acceso a la nómina sigue el permiso de nómina normal: el empleado puede ver su propio registro a través de Mi perfil → Nómina, y los gerentes o administradores necesitan la política de nómina para la lista de toda la empresa. El móvil añade una puerta de contraseña antes de mostrar la nómina del propio empleado, y el desbloqueo dura cinco minutos por empresa. La puerta protege las cifras salariales en un teléfono compartido o desbloqueado; no reemplaza la verificación de permisos del lado del servidor.",
            fr: "L'accès à la paie suit la permission de payer normale: l'employé peut voir son propre dossier par l'intermédiaire de Mon profil → La paie, et les gestionnaires ou administrateurs ont besoin de la politique de paie pour la liste de l'entreprise. Mobile ajoute une porte de mot de passe avant de montrer la paie de l'employé, et le déverrouillage dure cinq minutes par entreprise. La porte protège les chiffres salariaux sur un téléphone partagé ou déverrouillé; elle ne remplace pas la vérification d'autorisation côté serveur.",
            id: "Akses Payroll mengikuti izin gaji normal: Karyawan dapat melihat catatan mereka sendiri melalui Profil saya, dan manajer atau administrator membutuhkan kebijakan gaji untuk daftar perusahaan-luas. Mobile menambahkan gerbang password sebelum menunjukkan gaji karyawan sendiri, dan kunci berlangsung lima menit per perusahaan. Gerbang melindungi angka gaji pada telepon yang dipakai bersama atau tidak; ini tidak menggantikan cek ijin sisi pelayan.",
            vi: "Quyền xem bảng lương theo chính sách bảng lương thông thường: nhân viên xem bản ghi của mình qua My Profile → Payroll, còn quản lý hoặc quản trị viên cần chính sách bảng lương cho danh sách toàn công ty. Di động thêm cổng mật khẩu trước khi hiện bảng lương của chính nhân viên, và lần mở khóa kéo dài năm phút cho mỗi công ty. Cổng này bảo vệ số tiền lương trên điện thoại dùng chung hoặc đang mở; nó không thay thế kiểm tra quyền phía máy chủ."
          }
        }
      ]
    },
    {
      slug: "what-kpi-measures",
      question: {
        en: "What does KPI measure today?",
        es: "¿Qué mide el KPI hoy?",
        fr: "Que mesure le KPI aujourd'hui?",
        id: "Apa yang KPI ukur hari ini?",
        vi: "KPI hiện đo lường gì?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "KPI v1 measures paid orders per employee: how many paid orders an employee is credited with, and the revenue those orders represent. It is a visibility tool, not a bonus engine. Scores are computed on demand for a date range, so changing a rule changes the next view without rewriting history. Tasks, projects, attendance, and manual metrics are not part of v1; they would be added as new metric classes.",
            es: "KPI v1 mide los pedidos pagados por empleado: cuántos pedidos pagados se le acreditan a un empleado y los ingresos que representan esos pedidos. Es una herramienta de visibilidad, no un motor de bonificación. Las puntuaciones se calculan según demanda para un rango de fechas, por lo que cambiar una regla cambia la siguiente vista sin reescribir el historial. Las tareas, proyectos, asistencia y métricas manuales no forman parte de la versión 1; se agregarían como nuevas clases métricas.",
            fr: "KPI v1 mesure les commandes payées par employé : combien de commandes payées un employé est crédité, et les recettes que ces commandes représentent. C'est un outil de visibilité, pas un moteur bonus. Les scores sont calculés sur demande pour une plage de dates, donc changer une règle change la vue suivante sans réécrire l'historique. Les tâches, les projets, la présence et les mesures manuelles ne font pas partie de v1; elles seraient ajoutées comme nouvelles classes métriques.",
            id: "KPI v1 tindakan dibayar perintah per karyawan: berapa banyak perintah dibayar seorang karyawan dikreditkan dengan, dan pendapatan mereka perintah mewakili. Ini adalah alat visibilitas, bukan mesin bonus. Nilai dihitung dengan permintaan untuk rentang tanggal, sehingga mengubah aturan mengubah pandangan berikutnya tanpa menulis ulang sejarah. Tugas, proyek, kehadiran, dan metrik manual bukan bagian dari v1; mereka akan ditambahkan sebagai kelas metrik baru.",
            vi: "KPI v1 đo đơn hàng đã thanh toán theo nhân viên: nhân viên được ghi nhận bao nhiêu đơn đã trả và doanh thu của các đơn đó. Đây là công cụ nhìn nhận, không phải công cụ tính thưởng. Điểm được tính khi xem theo khoảng ngày, nên đổi quy tắc sẽ đổi lần xem tiếp theo mà không viết lại lịch sử. Công việc, dự án, chấm công và chỉ số nhập tay không thuộc v1; chúng sẽ được thêm như các lớp chỉ số mới."
          }
        }
      ]
    },
    {
      slug: "kpi-attribution",
      question: {
        en: "How is an order credited to an employee, and what happens to unattributed orders?",
        es: "¿Cómo se acredita un pedido a un empleado y qué sucede con los pedidos no atribuidos?",
        fr: "Comment un ordre est-il crédité à un employé, et qu'arrive-t-il aux ordres non attribués?",
        id: "Bagaimana perintah dikreditkan kepada karyawan, dan apa yang terjadi dengan perintah yang tidak berhubungan?",
        vi: "Đơn hàng được ghi công cho nhân viên thế nào và đơn không có nhân viên ra sao?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The order stores one credited employee, which is not always the creator. POS sets the signed-in employee, and the web order form exposes an employee picker that defaults to the signed-in person. Historical orders with no employee stay unattributed: they are shown in a separate leaderboard line and excluded from employee scores, so a low score caused by missing attribution is visible instead of hidden. One order cannot be split across employees.",
            es: "El pedido almacena un empleado acreditado, que no siempre es el creador. POS establece el empleado que ha iniciado sesión y el formulario de pedido web expone un selector de empleados que de forma predeterminada es la persona que ha iniciado sesión. Historical orders with no employee stay unattributed: they are shown in a separate leaderboard line and excluded from employee scores, so a low score caused by missing attribution is visible instead of hidden. Un pedido no se puede dividir entre empleados.",
            fr: "La commande stocke un employé crédité, ce qui n'est pas toujours le créateur. Le POS définit l'employé inscrit, et le formulaire de commande Web expose un employé qui choisit par défaut l'employé inscrit. Les ordres historiques sans employé restent non attribués : ils sont montrés dans une ligne de classement séparée et exclus des notes des employés, de sorte qu'un faible score causé par l'attribution manquante est visible au lieu de caché. Un seul ordre ne peut être réparti entre les employés.",
            id: "Pesanan toko satu karyawan dikreditkan, yang tidak selalu pencipta. POS menetapkan tanda-tanda pada karyawan, dan urutan web mengekspos sebuah pemetik karyawan yang baku pada sinyal-secara pribadi. Perintah historis tanpa karyawan tetap tidak dikaitkan: mereka ditampilkan dalam baris leaderboard terpisah dan dikeluarkan dari skor karyawan, sehingga skor rendah disebabkan oleh atraksi hilang terlihat bukan tersembunyi. Satu pesanan tidak dapat dibagi di seluruh karyawan.",
            vi: "Đơn hàng lưu một nhân viên được ghi công, không nhất thiết là người tạo. POS đặt nhân viên đang đăng nhập, và biểu mẫu đơn trên web có bộ chọn nhân viên mặc định là người đang đăng nhập. Đơn cũ không có nhân viên sẽ ở trạng thái chưa gán: hiện ở một dòng riêng trên bảng xếp hạng và bị loại khỏi điểm nhân viên, nên điểm thấp do thiếu ghi công sẽ hiện ra thay vì bị che. Một đơn không thể chia cho nhiều nhân viên."
          }
        }
      ]
    },
    {
      slug: "kpi-targets-periods",
      question: {
        en: "How do KPI targets, weights, and periods work?",
        es: "¿Cómo funcionan los objetivos, ponderaciones y períodos de KPI?",
        fr: "Comment fonctionnent les cibles, les poids et les périodes de l'ICP?",
        id: "Bagaimana target KPI, bobot, dan periode bekerja?",
        vi: "Mục tiêu, trọng số và kỳ KPI hoạt động thế nào?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Each KPI rule has a metric, a direction (higher or lower is better), a period, an optional target, a weight, and optional category/branch/department/role scope. Achievement is actual divided by target, or target divided by actual for lower-is-better metrics, uncapped and rounded to one decimal; a rule without a target is shown but excluded from the composite. The composite is the weighted average of the scored rules. Periods include this month, last month, this quarter, last quarter, this year, and a custom range.",
            es: "Each KPI rule has a metric, a direction (higher or lower is better), a period, an optional target, a weight, and optional category/branch/department/role scope. El logro es el real dividido por el objetivo, o el objetivo dividido por el real para métricas de cuanto más bajo es mejor, sin límites y redondeado a un decimal; se muestra una regla sin un objetivo, pero se excluye del compuesto. El compuesto es el promedio ponderado de las reglas puntuadas. Los períodos incluyen este mes, el mes pasado, este trimestre, el último trimestre, este año y un rango personalizado.",
            fr: "Chaque règle de l'ICP a une métrique, une direction (plus élevée ou plus basse est meilleure), une période, une cible optionnelle, un poids et une catégorie/branche/département/rôle optionnel. La réalisation est réelle divisée par la cible, ou la cible divisée par la cible réelle pour les mesures de meilleure qualité inférieure, non plafonnée et arrondie à une décimale; une règle sans cible est affichée mais exclue du composite. Le composite est la moyenne pondérée des règles de notation. Les périodes comprennent ce mois, le mois dernier, ce trimestre, le trimestre dernier, cette année, et une gamme personnalisée.",
            id: "Setiap aturan KPI memiliki metrik, arah (lebih tinggi atau lebih rendah lebih baik), periode, target opsional, berat badan, dan kategori opsional / cabang / departemen / peran scope. Prestasi sebenarnya dibagi dengan target, atau target dibagi dengan aktual untuk metriks-kecil-lebih baik, uncapped dan dibulatkan ke satu desimal; aturan tanpa target ditampilkan tetapi dikecualikan dari komposit. Komposit adalah rata-rata berbobot dari aturan skor. Periode termasuk bulan ini, bulan lalu, kuartal ini, kuartal terakhir, tahun ini, dan kisaran khusus.",
            vi: "Mỗi quy tắc KPI có chỉ số, hướng (cao hơn hoặc thấp hơn là tốt), kỳ, mục tiêu tùy chọn, trọng số và phạm vi tùy chọn theo danh mục/chi nhánh/phòng ban/vai trò. Mức đạt là thực tế chia mục tiêu, hoặc mục tiêu chia thực tế với chỉ số thấp-hơn-tốt, không giới hạn trần và làm tròn một chữ số; quy tắc không có mục tiêu vẫn hiện nhưng không vào điểm tổng hợp. Điểm tổng hợp là trung bình có trọng số của các quy tắc được chấm. Kỳ gồm tháng này, tháng trước, quý này, quý trước, năm nay và khoảng tùy chọn."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Performance", vi: "Mở Hiệu suất" }, path: "company_performance_index_path" },
            { label: { en: "Open KPI Settings", vi: "Mở Cấu hình KPI" }, path: "company_kpi_configs_path" }
          ]
        }
      ]
    },
    {
      slug: "kpi-pay-link",
      status: "planned",
      question: {
        en: "Does KPI affect pay or bonuses?",
        es: "¿El KPI afecta el pago o las bonificaciones?",
        fr: "L'ICP affecte-t-elle la rémunération ou les primes?",
        id: "Apakah KPI mempengaruhi gaji atau bonus?",
        vi: "KPI có ảnh hưởng đến lương hoặc thưởng không?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "No. KPI is a visibility tool: it scores paid orders per employee for a selected period, with no result snapshots, bonus calculation, commission, or payroll link. A manager can use the scorecard in a review, but changing a payroll row is a separate action and is not automatic. Compensation automation and commission are tracked in the ERP backlog, not in KPI v1.",
            es: "No. KPI is a visibility tool: it scores paid orders per employee for a selected period, with no result snapshots, bonus calculation, commission, or payroll link. Un gerente puede usar el cuadro de mando en una revisión, pero cambiar una fila de nómina es una acción separada y no es automática. La automatización de la compensación y las comisiones se rastrean en el trabajo pendiente del ERP, no en el KPI v1.",
            fr: "C'est pas vrai. KPI est un outil de visibilité : il note les commandes payées par employé pour une période sélectionnée, sans instantanés de résultats, calcul de bonus, commission, ou lien de paye. Un gestionnaire peut utiliser la carte de pointage dans un examen, mais changer une ligne de paye est une action distincte et n'est pas automatique. L'automatisation et la commission de la rémunération sont suivies dans l'arriéré du PGI, et non dans KPI v1.",
            id: "Tidak. KPI adalah alat visibilitas: ia mencetak perintah dibayar per karyawan untuk periode yang dipilih, tanpa hasil snapshot, perhitungan bonus, komisi, atau link gaji. Manajer dapat menggunakan scorecard dalam sebuah ulasan, tapi mengubah baris gaji adalah tindakan terpisah dan tidak otomatis. Autokasi dan komisi kompensasi dilacak di backlog ERP, bukan di KPI v1.",
            vi: "Không. KPI là công cụ nhìn nhận: chấm điểm đơn đã thanh toán theo nhân viên trong kỳ đã chọn, không có ảnh chụp kết quả, tính thưởng, hoa hồng hay liên kết bảng lương. Quản lý có thể dùng bảng điểm khi đánh giá, nhưng sửa dòng bảng lương là thao tác riêng và không tự động. Tự động hóa lương thưởng và hoa hồng nằm trong backlog ERP, không thuộc KPI v1."
          }
        }
      ]
    }
  ]
}
