export default {
  key: "dashboard_analytics",
  icon: "dashboard",
  title: {
    en: "Dashboard & Analytics",
    vi: "Bảng điều khiển & Phân tích",
    es: "Panel de control y análisis",
    fr: "Tableau de bord & Analytique",
    id: "Dashboard & Analytics"
  },
  questions: [
    {
      slug: "dashboard-versus-analytics",
      question: {
        en: "What is the difference between Dashboard and Analytics?",
        vi: "Sự khác nhau giữa Bảng điều khiển và Phân tích là gì?",
        es: "¿Cuál es la diferencia entre panel y análisis?",
        fr: "Quelle est la différence entre Dashboard et Analytics ?",
        id: "Apa perbedaan antara Dashboard dan Analytics?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Dashboard is the morning briefing: what needs attention right now, with a fixed view of this month and the last 30 days. Analytics is the periodic review: choose a period and compare revenue, margin, customers, stock, and workforce with the period before. Dashboard links to Analytics for financial readers; Analytics does not replace the live operational numbers on the Dashboard.",
            vi: "Bảng điều khiển là bản tin buổi sáng: những gì cần chú ý ngay, với góc nhìn cố định của tháng này và 30 ngày gần nhất. Phân tích là buổi xem lại định kỳ: chọn một giai đoạn và so sánh doanh thu, lợi nhuận, khách hàng, tồn kho và nhân sự với giai đoạn trước. Bảng điều khiển có liên kết sang Phân tích cho người xem tài chính; Phân tích không thay thế các số vận hành trực tiếp trên Bảng điều khiển.",
            es: "Dashboard es la sesión informativa de la mañana: lo que necesita atención en este momento, con una vista fija de este mes y los últimos 30 días. Analytics es la revisión periódica: elija un período y compare los ingresos, el margen, los clientes, las existencias y la fuerza laboral con el período anterior. Enlaces del panel a Analytics para lectores financieros; Analytics no reemplaza los números operativos en vivo en el Panel.",
            fr: "Le tableau de bord est l'exposé du matin: ce qui a besoin d'attention en ce moment, avec une vue fixe de ce mois et des 30 derniers jours. L'analyse est l'examen périodique : choisissez une période et comparez les revenus, la marge, les clients, les stocks et les effectifs avec la période précédente. Liens de tableau de bord vers Analytics pour lecteurs financiers; L'analyse ne remplace pas les numéros opérationnels en direct sur le tableau de bord.",
            id: "Dashboard adalah pengarahan pagi: apa yang membutuhkan perhatian sekarang, dengan pandangan tetap bulan ini dan 30 hari terakhir. Analitik adalah ulasan periodik: Pilih periode dan perbandingan pendapatan, margin, pelanggan, saham, dan tenaga kerja dengan periode sebelumnya. Dashboard link ke Analitik untuk pembaca keuangan; Analisis tidak menggantikan nomor operasional langsung di Dashboard."
          }
        }
      ]
    },
    {
      slug: "dashboard-blocks",
      question: {
        en: "What does Dashboard show, and how do I hide blocks?",
        vi: "Bảng điều khiển hiển thị gì và làm sao ẩn các khối?",
        es: "¿Qué muestra el Panel y cómo oculto los bloques?",
        fr: "Qu'est-ce que Dashboard montre, et comment cacher des blocs ?",
        id: "Apa yang ditunjukkan Dashboard, dan bagaimana cara menyembunyikan blok?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Dashboard has up to ten blocks: company details, key metrics, revenue and orders, sales channels, needs attention, recent orders, top customers, staff today, upcoming events, and the company wallet. Open Config, uncheck the blocks you do not need, and save; hidden blocks keep their settings and can be restored later. The block order is fixed, and financial blocks are hidden automatically from employees who cannot read invoices.",
            vi: "Bảng điều khiển có tối đa mười khối: thông tin công ty, chỉ số chính, doanh thu và đơn hàng, kênh bán, việc cần chú ý, đơn hàng gần đây, khách hàng hàng đầu, nhân sự hôm nay, sự kiện sắp tới và ví công ty. Mở Config, bỏ chọn các khối không cần rồi lưu; khối bị ẩn vẫn giữ cấu hình và có thể bật lại sau. Thứ tự khối là cố định, và khối tài chính tự ẩn với nhân viên không có quyền xem hóa đơn.",
            es: "El panel tiene hasta diez bloques: detalles de la empresa, métricas clave, ingresos y pedidos, canales de ventas, necesidades de atención, pedidos recientes, principales clientes, personal actual, próximos eventos y la billetera de la empresa. Abra Config, desmarque los bloques que no necesita y guarde; Los bloques ocultos mantienen su configuración y se pueden restaurar más tarde. El orden de los bloques es fijo y los bloques financieros se ocultan automáticamente a los empleados que no pueden leer las facturas.",
            fr: "Dashboard a jusqu'à dix blocs: détails de l'entreprise, métriques clés, revenus et commandes, canaux de vente, besoin d'attention, commandes récentes, les meilleurs clients, le personnel aujourd'hui, les événements à venir, et le portefeuille de l'entreprise. Ouvrez Config, décochez les blocs dont vous n'avez pas besoin et enregistrez ; les blocs cachés conservent leurs paramètres et peuvent être restaurés plus tard. La commande par blocs est fixe, et les blocs financiers sont cachés automatiquement aux employés qui ne peuvent pas lire les factures.",
            id: "Dashboard memiliki hingga sepuluh blok: rincian perusahaan, metrik kunci, pendapatan dan perintah, saluran penjualan, kebutuhan perhatian, baru-baru ini perintah, pelanggan atas, staf hari ini, acara mendatang, dan dompet perusahaan. Buka Konfigurasi, uncheck blok yang tidak Anda butuhkan, dan simpan; blok tersembunyi menjaga pengaturan mereka dan dapat dipulihkan nanti. Urutan blok tetap, dan blok keuangan disembunyikan secara otomatis dari karyawan yang tidak bisa membaca faktur."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Dashboard config", vi: "Mở cấu hình Bảng điều khiển" }, path: "company_dashboard_path" }
          ]
        }
      ]
    },
    {
      slug: "dashboard-fixed-period",
      question: {
        en: "Why is Dashboard fixed to “this month”?",
        vi: "Vì sao Bảng điều khiển cố định ở “tháng này”?",
        es: "¿Por qué Dashboard está fijado en \"este mes\"?",
        fr: "Pourquoi le tableau de bord est-il fixé à ce mois ?",
        id: "Mengapa Dashboard tetap pada \"bulan ini\"?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The Dashboard is designed as a short morning briefing, so it always shows the current calendar month and a 30-day trend. Use Analytics when you need last month, the last six months, this year, or a comparison with the previous period. The month boundary follows the application time zone, so a company far from UTC can see the first or last day shift at the edge of a month.",
            vi: "Bảng điều khiển được thiết kế như bản tin buổi sáng ngắn, nên luôn hiển thị tháng dương lịch hiện tại và xu hướng 30 ngày. Dùng Phân tích khi cần tháng trước, sáu tháng gần nhất, năm nay hoặc so sánh với giai đoạn trước. Ranh giới tháng theo múi giờ của hệ thống, nên công ty ở múi giờ cách xa UTC có thể thấy ngày đầu hoặc ngày cuối bị lệch ở rìa tháng.",
            es: "El Panel está diseñado como una breve sesión informativa matutina, por lo que siempre muestra el mes calendario actual y una tendencia de 30 días. Utilice Analytics cuando necesite el mes pasado, los últimos seis meses, este año o una comparación con el período anterior. El límite del mes sigue la zona horaria de la aplicación, por lo que una empresa alejada de UTC puede ver el primer o el último turno de día al final de un mes.",
            fr: "Le tableau de bord est conçu comme un bref briefing matinal, donc il montre toujours le mois civil actuel et une tendance de 30 jours. Utilisez Analytics quand vous avez besoin le mois dernier, les six derniers mois, cette année, ou une comparaison avec la période précédente. La limite du mois suit le fuseau horaire d'application, de sorte qu'une entreprise loin de UTC peut voir le premier ou dernier quart de jour au bord d'un mois.",
            id: "Dashboard dirancang sebagai pengarahan singkat pagi, sehingga selalu menunjukkan bulan kalender saat ini dan tren 30 hari. Gunakan Analitik ketika Anda membutuhkan bulan lalu, enam bulan terakhir, tahun ini, atau perbandingan dengan periode sebelumnya. Batas bulan mengikuti zona waktu aplikasi, sehingga sebuah perusahaan jauh dari UTC dapat melihat pergeseran hari pertama atau terakhir di tepi bulan."
          }
        }
      ]
    },
    {
      slug: "dashboard-financial-blocks",
      question: {
        en: "Why do some employees not see financial blocks?",
        vi: "Vì sao một số nhân viên không thấy các khối tài chính?",
        es: "¿Por qué algunos empleados no ven bloqueos financieros?",
        fr: "Pourquoi certains employés ne voient-ils pas de blocs financiers?",
        id: "Mengapa beberapa karyawan tidak melihat blok keuangan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Revenue, margin, top customers, trend charts, and the wallet require permission to read invoices. Employees without that permission still see the operational blocks: attention items, recent orders, staff, and upcoming events. Block visibility is company-wide, while the financial gate is per employee, so two people can open the same Dashboard and see different money blocks. Grant the invoice read policy if a role needs the financial view.",
            vi: "Doanh thu, lợi nhuận, khách hàng hàng đầu, biểu đồ xu hướng và ví yêu cầu quyền xem hóa đơn. Nhân viên không có quyền đó vẫn thấy các khối vận hành: việc cần chú ý, đơn hàng gần đây, nhân sự và sự kiện sắp tới. Việc bật/tắt khối là toàn công ty, còn cổng tài chính là theo từng nhân viên, nên hai người có thể mở cùng Bảng điều khiển và thấy các khối tiền khác nhau. Hãy cấp chính sách xem hóa đơn nếu vai trò cần góc nhìn tài chính.",
            es: "Los ingresos, el margen, los principales clientes, los gráficos de tendencias y la billetera requieren permiso para leer las facturas. Los empleados sin ese permiso aún ven los bloques operativos: elementos de atención, pedidos recientes, personal y próximos eventos. La visibilidad de los bloques es para toda la empresa, mientras que la puerta financiera es por empleado, por lo que dos personas pueden abrir el mismo Panel y ver diferentes bloques de dinero. Otorgue la política de lectura de facturas si un rol necesita la vista financiera.",
            fr: "Les revenus, la marge, les principaux clients, les graphiques de tendances et le portefeuille doivent être autorisés à lire les factures. Les employés sans cette autorisation voient toujours les blocs opérationnels : les articles d'attention, les commandes récentes, le personnel et les événements à venir. La visibilité des blocs est à l'échelle de l'entreprise, tandis que la porte financière est par employé, de sorte que deux personnes peuvent ouvrir le même tableau de bord et voir différents blocs d'argent. Accorder la politique de lecture de la facture si un rôle a besoin de la vue financière.",
            id: "Pendapatan, margin, pelanggan atas, grafik tren, dan dompet membutuhkan izin untuk membaca faktur. Karyawan tanpa izin yang masih melihat blok operasional: perhatian item, baru-baru ini perintah, staf, dan acara-acara mendatang. Block visibility is company- wide, while the financial gate is per karyawan, so two people can open the same Dashboard and see different money blocks. Memberikan kebijakan baca faktur jika peran membutuhkan pandangan keuangan."
          }
        }
      ]
    },
    {
      slug: "revenue-and-margin",
      question: {
        en: "How is revenue calculated, and why can gross margin be blank?",
        vi: "Doanh thu được tính thế nào và vì sao biên lợi nhuận có thể trống?",
        es: "¿Cómo se calculan los ingresos y por qué el margen bruto puede estar en blanco?",
        fr: "Comment les recettes sont-elles calculées et pourquoi la marge brute peut-elle être vide?",
        id: "Bagaimana pendapatan dihitung, dan mengapa margin kotor bisa kosong?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Revenue is the total of paid invoices in the selected period, calculated by the same shared revenue calculator used by Analytics and KPI. Gross margin subtracts tracked cost from that revenue, so it is only meaningful when product costs are filled in. The cost-coverage figure beside it shows how much of the revenue has a known cost; when coverage is low, the margin is blank rather than a misleading zero. Fill product costs to improve both numbers.",
            vi: "Doanh thu là tổng hóa đơn đã thanh toán trong giai đoạn đã chọn, được tính bằng cùng bộ tính doanh thu dùng cho Phân tích và KPI. Biên lợi nhuận lấy doanh thu trừ giá vốn đã theo dõi, nên chỉ có ý nghĩa khi giá vốn sản phẩm đã được nhập. Chỉ số độ phủ giá vốn bên cạnh cho biết bao nhiêu phần doanh thu đã có giá vốn; khi độ phủ thấp, biên lợi nhuận để trống thay vì hiển thị số 0 gây hiểu nhầm. Hãy nhập giá vốn sản phẩm để cải thiện cả hai chỉ số.",
            es: "Los ingresos son el total de facturas pagadas en el período seleccionado, calculado con la misma calculadora de ingresos compartida utilizada por Analytics y KPI. El margen bruto resta el costo rastreado de esos ingresos, por lo que solo es significativo cuando se completan los costos del producto. La cifra de cobertura de costos al lado muestra qué parte de los ingresos tiene un costo conocido; cuando la cobertura es baja, el margen está en blanco en lugar de un cero engañoso. Complete los costos del producto para mejorar ambos números.",
            fr: "Les revenus correspondent au total des factures payées au cours de la période sélectionnée, calculées au moyen du même calculateur de revenus partagés utilisé par Analytics et KPI. La marge brute soustrait le coût suivi de ces revenus, de sorte qu'elle n'est significative que lorsque les coûts du produit sont comblés. Le chiffre de couverture des coûts à côté de celui-ci montre combien les revenus ont un coût connu; lorsque la couverture est faible, la marge est vide plutôt qu'un zéro trompeur. Remplissez les coûts du produit pour améliorer les deux nombres.",
            id: "Pendapatan adalah total faktur yang dibayar pada periode yang dipilih, dihitung oleh kalkulator pendapatan bersama yang sama yang digunakan oleh Analis dan KPI. Gross margin subtracts biaya dilacak dari pendapatan itu, sehingga hanya berarti ketika biaya produk diisi masuk Angka cost- cakupan di sampingnya menunjukkan berapa banyak pendapatan memiliki biaya yang diketahui; ketika cakupan rendah, margin kosong daripada nol menyesatkan. Biaya isi produk untuk meningkatkan kedua angka."
          }
        }
      ]
    },
    {
      slug: "analytics-periods-and-metrics",
      question: {
        en: "What periods, comparisons, and metrics does Analytics use?",
        vi: "Phân tích dùng những giai đoạn, so sánh và chỉ số nào?",
        es: "¿Qué períodos, comparaciones y métricas utiliza Analytics?",
        fr: "Quelles sont les périodes, les comparaisons et les mesures utilisées par Analytics?",
        id: "Periode apa, perbandingan, dan metrik tidak digunakan Analis?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Analytics offers this month, last month, the last six months, and this year. Every number is compared with the immediately previous period, not with the same period last year. The page covers key pillars, secondary metrics, revenue versus tracked cost, revenue mix by category and branch, top products and services, customer cohorts, inventory velocity, workforce hours, and top customers by lifetime value. Cohort retention is capped at six months, and there is no export, drill-down, or forecast yet.",
            vi: "Phân tích có tháng này, tháng trước, sáu tháng gần nhất và năm nay. Mọi con số được so với giai đoạn ngay trước đó, không phải cùng kỳ năm trước. Trang bao gồm các trụ cột chính, chỉ số phụ, doanh thu so với giá vốn, cơ cấu doanh thu theo danh mục và chi nhánh, sản phẩm/dịch vụ hàng đầu, nhóm khách hàng, tốc độ tồn kho, giờ nhân sự và khách hàng hàng đầu theo giá trị trọn đời. Tỷ lệ giữ chân nhóm khách hàng giới hạn ở sáu tháng, và chưa có xuất báo cáo, xem chi tiết hay dự báo.",
            es: "Ofertas de Analytics este mes, el mes pasado, los últimos seis meses y este año. Cada número se compara con el período inmediatamente anterior, no con el mismo período del año pasado. La página cubre pilares clave, métricas secundarias, ingresos versus costos rastreados, combinación de ingresos por categoría y sucursal, productos y servicios principales, cohortes de clientes, velocidad del inventario, horas de trabajo y clientes principales por valor de vida. La retención de la cohorte tiene un límite de seis meses y aún no hay exportaciones, desgloses ni pronósticos.",
            fr: "Analytics offre ce mois, le mois dernier, les six derniers mois, et cette année. Chaque nombre est comparé à la période précédente, et non à la même période l'année dernière. La page couvre les principaux piliers, les mesures secondaires, les revenus par rapport au coût suivi, la combinaison des revenus par catégorie et par branche, les principaux produits et services, les cohortes de clients, la vitesse d'inventaire, les heures de travail et les principaux clients par valeur à vie. La rétention de la cohorte est plafonnée à six mois et il n'y a pas encore d'exportation, de forage ou de prévision.",
            id: "Analisis menawarkan bulan ini, bulan lalu, enam bulan terakhir, dan tahun ini. Setiap nomor dibandingkan dengan segera periode sebelumnya, tidak dengan periode yang sama tahun lalu. Halaman ini mencakup pilar kunci, metrik sekunder, pendapatan versus biaya dilacak, campuran pendapatan dengan kategori dan cabang, produk dan jasa top, cohorts pelanggan, kecepatan inventaris, jam kerja, dan pelanggan atas dengan nilai seumur hidup. Retensi persekutuan ditutup pada enam bulan, dan tidak ada ekspor, bor-down, atau perkiraan belum."
          }
        }
      ]
    },
    {
      slug: "why-numbers-lag",
      question: {
        en: "Why don’t numbers update immediately?",
        vi: "Vì sao các con số không cập nhật ngay?",
        es: "¿Por qué los números no se actualizan inmediatamente?",
        fr: "Pourquoi ne pas mettre à jour immédiatement les numéros?",
        id: "Mengapa tidak nomor update segera?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Dashboard data is cached for about five minutes, so a sale or stock change can take a few minutes to appear there. Operational consoles are different: Store Manager refreshes every 60 seconds, Reception every 20 seconds, and both have a manual refresh. Analytics is calculated when you open or change the period, so it reflects the moment of the request. If a number still looks wrong after a refresh, check the source page (orders, invoices, or stock) before treating it as a reporting bug.",
            vi: "Dữ liệu Bảng điều khiển được lưu đệm khoảng năm phút, nên một lần bán hoặc thay đổi tồn kho có thể mất vài phút mới hiện ở đó. Các màn hình vận hành thì khác: Store Manager làm mới mỗi 60 giây, Reception mỗi 20 giây, và cả hai đều có nút làm mới tay. Phân tích được tính khi bạn mở hoặc đổi giai đoạn, nên phản ánh thời điểm yêu cầu. Nếu sau khi làm mới mà số vẫn sai, hãy kiểm tra trang nguồn (đơn hàng, hóa đơn hoặc tồn kho) trước khi coi đó là lỗi báo cáo.",
            es: "Los datos del panel se almacenan en caché durante unos cinco minutos, por lo que una venta o un cambio de stock puede tardar unos minutos en aparecer allí. Las consolas operativas son diferentes: Store Manager se actualiza cada 60 segundos, Recepción cada 20 segundos y ambas tienen una actualización manual. La analítica se calcula al abrir o cambiar el período, por lo que refleja el momento de la solicitud. Si un número todavía parece incorrecto después de una actualización, verifique la página de origen (pedidos, facturas o existencias) antes de tratarlo como un informe de error.",
            fr: "Les données du tableau de bord sont mises en cache pendant environ cinq minutes, de sorte qu'une vente ou un changement de stock peut prendre quelques minutes pour y apparaître. Les consoles opérationnelles sont différentes : Store Manager se rafraîchit toutes les 60 secondes, Réception toutes les 20 secondes, et les deux ont un rafraîchissement manuel. L'analyse est calculée lorsque vous ouvrez ou modifiez la période, donc elle reflète le moment de la demande. Si un nombre semble toujours mal après un rafraîchissement, vérifiez la page source (commandes, factures ou stock) avant de le traiter comme un bogue de déclaration.",
            id: "Data Dashboard tersimpan selama sekitar lima menit, sehingga penjualan atau pergantian saham dapat memakan waktu beberapa menit untuk muncul di sana. Konsol operasional berbeda: Manajer Toko menyegarkan setiap 60 detik, Penerimaan setiap 20 detik, dan keduanya memiliki penyegaran manual. Analitik dihitung ketika Anda membuka atau mengubah periode, sehingga mencerminkan saat permintaan. Jika angka masih tampak salah setelah menyegarkan, periksa halaman sumber (perintah, faktur, atau stok) sebelum menganggapnya sebagai bug pelaporan."
          }
        }
      ]
    }
  ]
}
