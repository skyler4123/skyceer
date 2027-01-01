export default {
  key: "credits_billing_usage",
  icon: "account_balance_wallet",
  title: {
    en: "Credits, billing & usage",
    vi: "Tín dụng, thanh toán & mức dùng",
    es: "Créditos, facturación y uso"
  },
  questions: [
    {
      slug: "how-the-app-charges",
      question: {
        en: "How does the app charge for usage?",
        vi: "Ứng dụng tính phí sử dụng như thế nào?",
        es: "¿Cómo cobra la aplicación por el uso?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The standard self-serve billing uses prepaid credits. A company wallet can hold three balances: plan credits from a subscription plan applied by our team, purchased credits from a top-up (main), and granted promotional credits (promo). Metered actions deduct after a successful request in this order: plan credits first, then promo, then main. There is no invoice-per-action; the wallet is the billing boundary, and Billing shows the purchase history behind the balance. A new company receives a promotional balance so it can start working immediately. Self-serve subscription plans are not available yet.",
            vi: "Hình thức thanh toán tự phục vụ tiêu chuẩn của ứng dụng dùng tín dụng trả trước. Ví công ty có thể giữ ba số dư: tín dụng gói từ gói thuê bao do chúng tôi áp dụng, tín dụng đã mua từ lần nạp (chính), và tín dụng khuyến mãi được tặng (khuyến mãi). Các thao tác tính phí sẽ trừ sau một yêu cầu thành công theo thứ tự: tín dụng gói trước, rồi khuyến mãi, rồi chính. Không có hóa đơn cho từng thao tác; ví là ranh giới thanh toán, và trang Thanh toán hiện lịch sử mua tạo nên số dư. Công ty mới nhận số dư khuyến mãi để dùng được ngay. Gói thuê bao tự đăng ký chưa khả dụng.",
            es: "La facturación de autoservicio estándar utiliza créditos prepagos. La billetera de una empresa puede contener tres saldos: créditos del plan de un plan de suscripción aplicado por nuestro equipo, créditos comprados de una recarga (principal) y créditos promocionales concedidos (promo). Las acciones medidas se deducen después de una solicitud exitosa en este orden: primero los créditos del plan, luego la promoción y luego la principal. No hay factura por acción; la billetera es el límite de facturación y Facturación muestra el historial de compras detrás del saldo. Una nueva empresa recibe un saldo promocional para que pueda empezar a trabajar inmediatamente. Los planes de suscripción de autoservicio aún no están disponibles."
          }
        }
      ]
    },
    {
      slug: "can-i-subscribe",
      question: {
        en: "Can I subscribe to a plan?",
        vi: "Tôi có thể đăng ký gói thuê bao không?",
        es: "¿Puedo suscribirme a un plan?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Not yet. Self-serve subscription plans are not available in the app. The app currently sells prepaid credits through Top Up. If a plan has been applied to your company, its plan credits appear on Usage and Billing, are used before promo and main because they expire, and unused plan credits expire at the end of the term. To ask whether a plan is available for your company, open Help Center.",
            vi: "Chưa. Gói thuê bao tự đăng ký chưa khả dụng trong ứng dụng. Ứng dụng hiện bán tín dụng trả trước qua Nạp tiền. Nếu công ty bạn đã được áp dụng gói, tín dụng gói sẽ hiện ở Mức dùng và Thanh toán, được dùng trước tín dụng khuyến mãi và chính vì sẽ hết hạn, và tín dụng gói chưa dùng sẽ hết hạn khi kỳ gói kết thúc. Để hỏi gói có sẵn cho công ty bạn không, hãy mở Trung tâm hỗ trợ.",
            es: "Todavía no. Los planes de suscripción de autoservicio no están disponibles en la aplicación. Actualmente, la aplicación vende créditos prepagos a través de Top Up. Si se aplicó un plan a su empresa, los créditos del plan aparecen en Uso y Facturación, se usan antes de la promoción y el principal porque vencen, y los créditos del plan no utilizados vencen al final del plazo. Para preguntar si hay un plan disponible para su empresa, abra el Centro de ayuda."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Help Center", vi: "Mở Trung tâm hỗ trợ" }, path: "company_company_tickets_path" },
            { label: { en: "Open Top Up", vi: "Mở Nạp tiền" }, path: "new_company_top_up_path" }
          ]
        }
      ]
    },
    {
      slug: "main-versus-promo-credits",
      question: {
        en: "What are plan, promo, and main credits?",
        vi: "Tín dụng gói, khuyến mãi và chính khác nhau thế nào?",
        es: "¿Qué son los créditos de plan, promoción y principal?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Plan credits come from a subscription plan applied to your company. They are spent first because they expire at the end of the plan term; unused plan credits are not carried over. Promo credits are granted by the app, a signup bonus, or a promotional campaign and are spent after plan credits. Main credits are purchased through a top-up and are spent last. The three balances together decide whether the company is active or suspended. Self-serve plans are not available yet.",
            vi: "Tín dụng gói đến từ gói thuê bao được áp dụng cho công ty bạn. Chúng được dùng trước vì sẽ hết hạn khi kỳ gói kết thúc; tín dụng gói chưa dùng không được chuyển sang kỳ sau. Tín dụng khuyến mãi do ứng dụng tặng, thưởng đăng ký hoặc chiến dịch khuyến mãi và được dùng sau tín dụng gói. Tín dụng chính được mua qua lần nạp và được dùng sau cùng. Ba số dư cộng lại quyết định công ty đang hoạt động hay bị tạm ngưng. Gói tự đăng ký chưa khả dụng.",
            es: "Los créditos del plan provienen de un plan de suscripción aplicado a su empresa. Se gastan primero porque vencen al final del plazo del plan; Los créditos del plan no utilizados no se transfieren. Los créditos promocionales los otorga la aplicación, un bono de registro o una campaña promocional y se gastan después de los créditos del plan. Los créditos principales se compran mediante una recarga y se gastan al final. Los tres saldos juntos deciden si la empresa está activa o suspendida. Los planes de autoservicio aún no están disponibles."
          }
        }
      ]
    },
    {
      slug: "which-actions-consume-credits",
      question: {
        en: "Which actions consume credits, and when exactly?",
        vi: "Thao tác nào tiêu tín dụng và trừ chính xác khi nào?",
        es: "¿Qué acciones consumen créditos y cuándo exactamente?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Credits are charged when records are created, at the flat rates in the rate table: a branch costs 1,000 credits, an employee 100, and a customer, product, stock, service, facility, or event record 50 each. Viewing pages is free. A creation is charged only after it succeeds, the charge appears on the Usage page right away, and it is settled from your balances within a few minutes. Stored files are charged separately once a day for space above the free tier. A charge never blocks creating the record.",
            vi: "Tín dụng được trừ khi tạo bản ghi, theo mức cố định trong bảng giá: một chi nhánh tốn 1.000 tín dụng, một nhân viên 100, và mỗi bản ghi khách hàng, sản phẩm, tồn kho, dịch vụ, cơ sở hoặc sự kiện tốn 50. Xem trang là miễn phí. Việc tạo chỉ bị trừ sau khi thành công, khoản trừ xuất hiện ngay trên trang Mức dùng, và được khấu trừ từ số dư của bạn trong vài phút. Tệp đã lưu được tính phí riêng mỗi ngày đối với dung lượng vượt mức miễn phí. Khoản trừ không bao giờ chặn việc tạo bản ghi.",
            es: "Los créditos se cargan cuando se crean registros, a las tarifas fijas de la tabla de tarifas: una sucursal cuesta 1000 créditos, un empleado 100 y un registro de cliente, producto, stock, servicio, instalación o evento 50 cada uno. Ver páginas es gratis. Una creación se cobra solo después de que tiene éxito, el cargo aparece en la página de Uso de inmediato y se liquida de sus saldos en unos minutos. Los archivos almacenados se cobran por separado una vez al día por el espacio superior al nivel gratuito. Un cargo nunca bloquea la creación del registro."
          }
        }
      ]
    },
    {
      slug: "zero-or-negative-balance",
      question: {
        en: "What happens when the balance reaches zero or goes negative?",
        vi: "Điều gì xảy ra khi số dư về 0 hoặc âm?",
        es: "¿Qué sucede cuando el saldo llega a cero o se vuelve negativo?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Deductions do not stop at zero; the wallet can go negative, and the total balance derives the company's status. At zero or below, the company is suspended: normal web, data, and mobile surfaces are blocked, while Top Up, Billing, Usage, and the FAQ remain available so the owner can recover. When a plan term ends, unused plan credits expire; the total of plan, promo, and main then decides the status. Topping up raises the balance and reactivates the company. There is no separate debt balance and no automatic credit card charge.",
            vi: "Việc trừ không dừng ở 0; ví có thể âm, và tổng số dư quyết định trạng thái công ty. Khi bằng 0 hoặc thấp hơn, công ty bị tạm ngưng: các bề mặt web, dữ liệu và di động thông thường bị chặn, trong khi Nạp tiền, Thanh toán, Mức dùng và FAQ vẫn mở để chủ sở hữu khắc phục. Khi kỳ gói kết thúc, tín dụng gói chưa dùng sẽ hết hạn; tổng của gói, khuyến mãi và chính sau đó quyết định trạng thái. Nạp tiền sẽ tăng số dư và kích hoạt lại công ty. Không có số dư nợ riêng và không tự động trừ thẻ tín dụng.",
            es: "Las deducciones no terminan en cero; la billetera puede volverse negativa y el saldo total deriva el estado de la empresa. En cero o menos, la empresa se suspende: las superficies web, de datos y móviles normales se bloquean, mientras que la recarga, la facturación, el uso y las preguntas frecuentes permanecen disponibles para que el propietario pueda recuperarse. Cuando finaliza el plazo de un plan, los créditos del plan no utilizados caducan; el total del plan, promoción y principal decide el estado. La recarga incrementa el saldo y reactiva la empresa. No hay un saldo de deuda separado ni un cargo automático a la tarjeta de crédito."
          }
        }
      ]
    },
    {
      slug: "top-up-options",
      question: {
        en: "How do I top up, and which payment options are available?",
        vi: "Làm sao nạp tiền và có những phương thức nào?",
        es: "¿Cómo realizo una recarga y qué opciones de pago están disponibles?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open Top Up from the System group. The page shows the country-based credit tiers and the company payment options, then starts the selected gateway flow; a completed company order creates the invoice and transaction and credits the wallet. Cash and mock QR/redirect methods are set up for you, while external gateways stay inactive until merchant credentials are configured. The available tiers depend on the company's country, so the same money can buy a different credit amount in another market. Top Up sells prepaid credits only; it does not sell subscription plans yet.",
            vi: "Mở Nạp tiền trong nhóm Hệ thống. Trang hiện các mức tín dụng theo quốc gia và phương thức thanh toán của công ty, rồi bắt đầu luồng cổng đã chọn; đơn hàng công ty hoàn tất sẽ tạo hóa đơn, giao dịch và cộng vào ví. Tiền mặt và QR/chuyển hướng mô phỏng được tạo sẵn, còn cổng bên ngoài vẫn tắt cho đến khi cấu hình thông tin merchant. Các mức có sẵn phụ thuộc quốc gia công ty, nên cùng số tiền có thể mua lượng tín dụng khác ở thị trường khác. Nạp tiền chỉ bán tín dụng trả trước; chưa bán gói thuê bao.",
            es: "Abra Recargar desde el grupo Sistema. La página muestra los niveles de crédito basados ​​en el país y las opciones de pago de la empresa, luego inicia el flujo de la pasarela seleccionada; un pedido de empresa completado crea la factura y la transacción y acredita la billetera. Los métodos de redireccionamiento/QR simulados y en efectivo se configuran para usted, mientras que las puertas de enlace externas permanecen inactivas hasta que se configuran las credenciales del comerciante. Los niveles disponibles dependen del país de la empresa, por lo que con el mismo dinero se puede comprar una cantidad de crédito diferente en otro mercado. Top Up vende créditos prepagos únicamente; todavía no vende planes de suscripción."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Top Up", vi: "Mở Nạp tiền" }, path: "new_company_top_up_path" }
          ]
        }
      ]
    },
    {
      slug: "usage-and-billing-pages",
      question: {
        en: "What do the Usage and Billing pages show?",
        vi: "Trang Mức dùng và Thanh toán hiển thị gì?",
        es: "¿Qué muestran las páginas Uso y Facturación?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Usage shows the wallet snapshot, the last seven daily totals, today's live counter, and the monthly total; its Resource Logs list the settled resource charges, newest first, with no toggle needed. Billing shows the wallet snapshot and the purchase history behind it: company orders, their invoices, and transactions. When a plan is active, both pages show plan credits and the plan expiry alongside promo and main credits. Both are read-only and stay available while the company is suspended, because they are how the owner understands and fixes the balance.",
            vi: "Mức dùng hiện ảnh chụp ví, tổng bảy ngày gần nhất, bộ đếm trực tiếp hôm nay và tổng tháng; mục Nhật ký tài nguyên liệt kê các khoản trừ tài nguyên đã quyết toán, mới nhất trước, không cần bật/tắt. Thanh toán hiện ảnh chụp ví và lịch sử mua phía sau: đơn hàng công ty, hóa đơn và giao dịch. Khi có gói đang hoạt động, cả hai trang hiện tín dụng gói và ngày hết hạn cùng với tín dụng khuyến mãi và chính. Cả hai chỉ đọc và vẫn mở khi công ty bị tạm ngưng, vì đây là cách chủ sở hữu hiểu và sửa số dư.",
            es: "El uso muestra la instantánea de la billetera, los últimos siete totales diarios, el contador en vivo de hoy y el total mensual; sus Registros de recursos enumeran los cargos de recursos liquidados, los más nuevos primero, sin necesidad de alternar. Facturación muestra la instantánea de la billetera y el historial de compras detrás de ella: pedidos de la empresa, sus facturas y transacciones. Cuando un plan está activo, ambas páginas muestran los créditos del plan y el vencimiento del plan junto con los créditos promocionales y principales. Ambos son de solo lectura y permanecen disponibles mientras la empresa esté suspendida, porque así es como el propietario entiende y fija el saldo."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Usage", vi: "Mở Mức dùng" }, path: "company_usage_path" },
            { label: { en: "Open Billing", vi: "Mở Thanh toán" }, path: "company_billing_path" }
          ]
        }
      ]
    },
    {
      slug: "jobs-and-imports-free",
      question: {
        en: "Are imports or background jobs charged?",
        vi: "Nhập dữ liệu hoặc tiến trình nền có bị tính phí không?",
        es: "¿Se cobran importaciones o trabajos en segundo plano?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "No. Only a user action deducts credits for usage. Background processing, imports, order completion, demo data, and promo campaigns are free-credit. Those processes may still grant credits, such as a top-up completion or a promo campaign, and they may count usage, but they never charge usage. The one exception is the scheduled plan balance job: when a subscription term ends, it expires the unused plan credits (they are forfeited, not charged) and activates the next plan. It never records usage. This keeps a suspended company's background processing from digging a deeper negative balance.",
            vi: "Không. Chỉ thao tác của người dùng mới trừ tín dụng cho mức dùng. Xử lý nền, nhập dữ liệu, hoàn tất đơn, dữ liệu demo và chiến dịch khuyến mãi là miễn phí tín dụng. Các tiến trình đó vẫn có thể tặng tín dụng, như hoàn tất nạp tiền hoặc chiến dịch khuyến mãi, và có thể ghi nhận mức dùng, nhưng không bao giờ tính phí sử dụng. Một ngoại lệ là tiến trình cân bằng gói theo lịch: khi kỳ gói kết thúc, nó cho tín dụng gói chưa dùng hết hạn (bị mất, không bị tính phí) và kích hoạt gói kế tiếp. Nó không bao giờ ghi nhận mức dùng. Điều này ngăn xử lý nền của công ty bị tạm ngưng làm số dư âm sâu hơn.",
            es: "No. Sólo la acción del usuario deduce créditos por uso. El procesamiento en segundo plano, las importaciones, la finalización de pedidos, los datos de demostración y las campañas promocionales son crédito gratuito. Esos procesos aún pueden otorgar créditos, como la finalización de una recarga o una campaña promocional, y pueden contar el uso, pero nunca lo cobran. La única excepción es el trabajo de saldo del plan programado: cuando finaliza el plazo de una suscripción, los créditos del plan no utilizados expiran (se pierden, no se cobran) y se activa el siguiente plan. Nunca registra el uso. Esto evita que el procesamiento en segundo plano de una empresa suspendida descubra un saldo negativo más profundo."
          }
        }
      ]
    }
  ]
}
