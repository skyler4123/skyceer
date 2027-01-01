export default {
  key: "pos_checkout",
  icon: "point_of_sale",
  title: {
    en: "POS & checkout",
    vi: "POS & thanh toán",
    es: "Punto de venta y pago"
  },
  questions: [
    {
      slug: "pos-prerequisites",
      question: {
        en: "What must be enabled before a cashier can use POS?",
        vi: "Cần bật gì trước khi thu ngân dùng được POS?",
        es: "¿Qué se debe habilitar antes de que un cajero pueda usar POS?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Three things must line up: the POS operation must be active at the branch, the cashier's role must be allowed by that operation, and at least one payment method must be active for the branch. The branch also needs products or services with selling prices, and a tax configuration if you charge tax. If the launch icon is disabled, the tooltip names the missing piece instead of failing silently.",
            vi: "Ba điều kiện phải khớp: vận hành POS phải đang hoạt động tại chi nhánh, vai trò của thu ngân phải được vận hành đó cho phép, và ít nhất một phương thức thanh toán phải đang hoạt động cho chi nhánh. Chi nhánh cũng cần sản phẩm hoặc dịch vụ có giá bán, và cấu hình thuế nếu bạn thu thuế. Nếu nút mở bị vô hiệu, chú thích sẽ nêu phần còn thiếu thay vì im lặng.",
            es: "Se deben alinear tres cosas: la operación POS debe estar activa en la sucursal, el rol del cajero debe estar permitido por esa operación y al menos un método de pago debe estar activo para la sucursal. La sucursal también necesita productos o servicios con precios de venta y una configuración de impuestos si cobra impuestos. Si el ícono de inicio está deshabilitado, la información sobre herramientas nombra la pieza que falta en lugar de fallar silenciosamente."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Operations", vi: "Mở Vận hành" }, path: "company_operations_path" },
            { label: { en: "Open Payment Methods", vi: "Mở Phương thức thanh toán" }, path: "company_payment_method_appointments_path" }
          ]
        }
      ]
    },
    {
      slug: "start-sale-and-scan",
      question: {
        en: "How do I start a sale, scan a barcode, and add a product or service?",
        vi: "Làm sao bắt đầu bán, quét mã vạch và thêm sản phẩm hoặc dịch vụ?",
        es: "¿Cómo inicio una venta, escaneo un código de barras y agrego un producto o servicio?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Open POS from Operations, then use the search field at the top of the catalog: it doubles as the barcode input, and F1 focuses it. Type a name or code to search, or scan an exact product code to add one unit immediately. You can also click a product card or a service card, switch categories with the pills, and change the quantity in the cart. A code that is not found shows a message and leaves the cart unchanged.",
            vi: "Mở POS từ Vận hành, sau đó dùng ô tìm kiếm ở đầu danh mục: ô này cũng là ô quét mã vạch, và phím F1 đưa con trỏ vào đó. Gõ tên hoặc mã để tìm, hoặc quét đúng mã sản phẩm để thêm ngay một đơn vị. Bạn cũng có thể bấm thẻ sản phẩm hoặc thẻ dịch vụ, chuyển danh mục bằng các nút tròn, và đổi số lượng trong giỏ. Mã không tìm thấy sẽ hiện thông báo và giỏ hàng không đổi.",
            es: "Abra POS desde Operaciones, luego use el campo de búsqueda en la parte superior del catálogo: también funciona como entrada del código de barras y F1 lo enfoca. Escriba un nombre o código para buscar, o escanee un código de producto exacto para agregar una unidad inmediatamente. También puede hacer clic en una tarjeta de producto o de servicio, cambiar de categoría con las píldoras y cambiar la cantidad en el carrito. Un código que no se encuentra muestra un mensaje y deja el carrito sin cambios."
          }
        }
      ]
    },
    {
      slug: "parallel-customers",
      question: {
        en: "How do I serve several customers at the same time?",
        vi: "Làm sao phục vụ nhiều khách cùng lúc?",
        es: "¿Cómo atiendo a varios clientes al mismo tiempo?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use New Customer above the catalog to open another cart tab. Each tab keeps its own items, customer, and quantities, so you can pause one sale, serve the next person, and switch back. The tabs live in the browser, so a refresh keeps them but a different browser or tablet does not see them. You cannot close the last open tab, and closing a tab discards its cart after confirmation.",
            vi: "Dùng New Customer phía trên danh mục để mở thêm thẻ giỏ hàng. Mỗi thẻ giữ mặt hàng, khách hàng và số lượng riêng, nên bạn có thể tạm dừng một đơn, phục vụ người tiếp theo rồi quay lại. Các thẻ nằm trong trình duyệt, nên tải lại vẫn còn nhưng trình duyệt hoặc máy tính bảng khác sẽ không thấy. Không thể đóng thẻ cuối cùng, và đóng thẻ sẽ bỏ giỏ hàng sau khi xác nhận.",
            es: "Utilice Nuevo Cliente encima del catálogo para abrir otra pestaña del carrito. Cada pestaña mantiene sus propios artículos, clientes y cantidades, por lo que puede pausar una venta, atender a la siguiente persona y volver atrás. Las pestañas se encuentran en el navegador, por lo que una actualización las mantiene pero un navegador o tableta diferente no las ve. No puede cerrar la última pestaña abierta y al cerrar una pestaña se descarta su carrito después de la confirmación."
          }
        }
      ]
    },
    {
      slug: "attach-customer",
      question: {
        en: "How do I attach a customer, and when should I use walk-in?",
        vi: "Làm sao gắn khách hàng và khi nào dùng khách tại quầy?",
        es: "¿Cómo puedo vincular a un cliente y cuándo debo utilizar el walk-in?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use the customer card in the sale panel and search by customer ID, phone number, or name; press Enter to attach the match. If the customer is not registered, leave the sale as Walk-in — it is a valid sale and keeps the receipt clean. Clear removes the attached customer and returns the tab to Walk-in. Attaching a customer is what lets the sale appear in that customer's order history and top-customer reports.",
            vi: "Dùng thẻ khách hàng trong bảng bán và tìm theo mã khách hàng, số điện thoại hoặc tên; nhấn Enter để gắn kết quả. Nếu khách chưa đăng ký, hãy để đơn là Khách tại quầy — đơn vẫn hợp lệ và biên lai vẫn rõ ràng. Clear sẽ bỏ khách đã gắn và đưa thẻ về Khách tại quầy. Gắn khách hàng là cách để đơn xuất hiện trong lịch sử đơn của khách và báo cáo khách hàng hàng đầu.",
            es: "Utilice la tarjeta de cliente en el panel de venta y busque por ID de cliente, número de teléfono o nombre; presione Enter para adjuntar la coincidencia. Si el cliente no está registrado, deje la venta como sin cita previa: es una venta válida y mantiene el recibo limpio. Borrar elimina el cliente adjunto y devuelve la pestaña a Walk-in. Adjuntar un cliente es lo que permite que la venta aparezca en el historial de pedidos de ese cliente y en los informes de clientes principales."
          }
        }
      ]
    },
    {
      slug: "stock-cap",
      question: {
        en: "Why is the quantity capped by the “in stock” number?",
        vi: "Vì sao số lượng bị giới hạn bởi số “còn hàng”?",
        es: "¿Por qué la cantidad está limitada por el número \"en stock\"?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "POS sells from one selling pile: the available quantity in the warehouse the app chooses for selling, usually the main warehouse and oldest stock first. The cart cannot exceed that available number, and the server rejects an over-stock checkout even if the browser is out of date. The number is available (on hand minus reserved), not on hand, so an unpaid order or event hold can make a product look short. The warehouse name beside the number tells you which pile it is.",
            vi: "POS bán từ một nguồn tồn: số lượng khả dụng trong kho ứng dụng chọn để bán, thường là kho chính và lô cũ nhất trước. Giỏ hàng không thể vượt số khả dụng đó, và máy chủ sẽ từ chối thanh toán vượt tồn kể cả khi trình duyệt đã cũ. Con số là khả dụng (tồn thực trừ đã giữ), không phải tồn thực, nên một đơn chưa thanh toán hoặc lượt giữ chỗ có thể làm sản phẩm trông thiếu. Tên kho cạnh con số cho biết đang lấy từ nguồn nào.",
            es: "El POS vende desde una pila de ventas: la cantidad disponible en el almacén que la aplicación elige para vender, generalmente el almacén principal y el stock más antiguo primero. El carrito no puede exceder ese número disponible y el servidor rechaza un pago por exceso de existencias incluso si el navegador no está actualizado. El número está disponible (disponible menos reservado), no disponible, por lo que un pedido impago o una retención por evento pueden hacer que un producto parezca corto. El nombre del almacén al lado del número indica de qué pila se trata."
          }
        }
      ]
    },
    {
      slug: "price-ownership",
      status: "planned",
      question: {
        en: "Who sets the price, and can a cashier override it?",
        vi: "Ai đặt giá và thu ngân có thể sửa giá không?",
        es: "¿Quién fija el precio? ¿Puede un cajero anularlo?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The server sets the price from the product or service record; the browser sends only item IDs and quantities, so a tampered cart cannot invent a cheaper price. A cashier cannot override the price at the till today, and there is no open-item or manual-price button. If a one-off price is needed, the current workaround is to create the item in the catalog with the intended price, or handle the difference outside POS. Manager-approved overrides with an audit trail are tracked in the backlog.",
            vi: "Máy chủ đặt giá từ bản ghi sản phẩm hoặc dịch vụ; trình duyệt chỉ gửi mã mặt hàng và số lượng, nên giỏ hàng bị can thiệp không thể tạo ra giá rẻ hơn. Thu ngân hiện không thể sửa giá tại quầy, và không có nút mặt hàng mở hay nhập giá tay. Nếu cần giá một lần, cách hiện tại là tạo mặt hàng trong danh mục với giá mong muốn, hoặc xử lý phần chênh lệch ngoài POS. Việc cho quản lý duyệt sửa giá kèm nhật ký đang được ghi trong backlog.",
            es: "El servidor fija el precio a partir del registro del producto o servicio; el navegador envía sólo los ID de los artículos y las cantidades, por lo que un carrito manipulado no puede inventar un precio más barato. Un cajero no puede anular el precio en la caja registradora de hoy y no hay ningún botón para abrir artículos ni para fijar precios manualmente. Si se necesita un precio único, la solución actual es crear el artículo en el catálogo con el precio previsto o gestionar la diferencia fuera del punto de venta. Las anulaciones aprobadas por el gerente con un seguimiento de auditoría se rastrean en el trabajo pendiente."
          }
        }
      ]
    },
    {
      slug: "tax-at-checkout",
      question: {
        en: "How is tax applied at checkout?",
        vi: "Thuế được áp dụng khi thanh toán như thế nào?",
        es: "¿Cómo se aplican los impuestos al finalizar la compra?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "POS reads each item's tax code, allocates any discount across the lines, and calculates tax per line. A code can add tax on top or include it in the price. The order line and invoice keep the code, rate, treatment, taxable amount, and tax amount, and the receipt groups tax by code. When a line has no code, the company default from Tax Config applies; a zero rate hides the tax row. A later rate change cannot rewrite an open sale or a paid receipt.",
            vi: "POS đọc mã thuế của từng mục, phân bổ giảm giá theo từng dòng và tính thuế theo dòng. Mỗi mã có thể cộng thuế lên trên hoặc đã bao gồm trong giá. Dòng đơn và hóa đơn giữ mã, mức thuế, cách tính, tiền chịu thuế và tiền thuế; biên lai nhóm thuế theo mã. Khi dòng chưa có mã, mức mặc định trong Cấu hình thuế sẽ áp dụng; mức 0 sẽ ẩn dòng thuế. Đổi thuế sau này không viết lại đơn đang mở hoặc biên lai đã thanh toán.",
            es: "POS lee el código de impuestos de cada artículo, asigna cualquier descuento entre las líneas y calcula el impuesto por línea. Un código puede añadir impuestos encima o incluirlos en el precio. La línea de pedido y la factura mantienen el código, la tasa, el tratamiento, el monto imponible y el monto del impuesto, y el recibo agrupa los impuestos por código. Cuando una línea no tiene código, se aplica el valor predeterminado de la empresa de Tax Config; una tasa cero oculta la fila de impuestos. Un cambio de tarifa posterior no puede reescribir una venta abierta o un recibo pagado."
          }
        },
        {
          type: "links",
          items: [
            { label: { en: "Open Tax Config", vi: "Mở Cấu hình thuế" }, path: "company_tax_config_path" }
          ]
        }
      ]
    },
    {
      slug: "apply-discount",
      question: {
        en: "How do I apply a discount code?",
        vi: "Làm sao áp dụng mã giảm giá?",
        es: "¿Cómo aplico un código de descuento?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Create the order first, then enter the code in the discount field and choose Apply; the field appears only after ORDER because the discount is reserved against a real order. A valid code shows its name and amount off, and the total updates before payment. Remove releases the code, as do void and an abandoned QR payment. The code is consumed only when the invoice is paid, and the receipt shows the discount line when it is greater than zero.",
            vi: "Tạo đơn trước, sau đó nhập mã vào ô giảm giá và chọn Apply; ô này chỉ hiện sau khi bấm ORDER vì mã được giữ trên một đơn thật. Mã hợp lệ hiện tên và số tiền giảm, tổng cập nhật trước khi thanh toán. Remove sẽ giải phóng mã, tương tự khi hủy đơn hoặc bỏ dở thanh toán QR. Mã chỉ bị dùng khi hóa đơn được thanh toán, và biên lai hiện dòng giảm giá khi số tiền lớn hơn 0.",
            es: "Primero cree el pedido, luego ingrese el código en el campo de descuento y elija Aplicar; el campo aparece solo después del PEDIDO porque el descuento está reservado para un pedido real. Un código válido muestra su nombre y monto de descuento, y el total se actualiza antes del pago. Eliminar libera el código, al igual que anular y abandonar un pago QR. El código se consume sólo cuando se paga la factura y el recibo muestra la línea de descuento cuando es mayor que cero."
          }
        }
      ]
    },
    {
      slug: "cash-and-qr",
      question: {
        en: "How do cash payments, change, and QR payments work?",
        vi: "Thanh toán tiền mặt, tiền thừa và QR hoạt động thế nào?",
        es: "¿Cómo funcionan los pagos en efectivo, cambio y pagos QR?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "The payment buttons come from the payment methods appointed to the branch. For cash, enter the amount received or use a quick-cash button; POS computes the change live before you confirm. For QR, POS shows the code and waits for the gateway confirmation; Cancel while waiting voids the pending transaction and releases the order. A paid sale shows Print Receipt and New Sale, and the payment is recorded against the invoice, not against the cart.",
            vi: "Các nút thanh toán lấy từ phương thức thanh toán được gán cho chi nhánh. Với tiền mặt, nhập số tiền nhận hoặc dùng nút tiền nhanh; POS tính tiền thừa ngay trước khi xác nhận. Với QR, POS hiện mã và chờ cổng thanh toán xác nhận; nút Cancel khi đang chờ sẽ hủy giao dịch đang chờ và giải phóng đơn. Đơn đã thanh toán hiện Print Receipt và New Sale, và khoản thanh toán được ghi vào hóa đơn, không phải vào giỏ hàng.",
            es: "Los botones de pago provienen de los medios de pago asignados a la sucursal. Para efectivo, ingrese el monto recibido o use un botón de pago rápido; POS calcula el cambio en vivo antes de confirmarlo. Para QR, el POS muestra el código y espera la confirmación de la puerta de enlace; Cancelar mientras se espera anula la transacción pendiente y libera la orden. Una venta pagada muestra Imprimir recibo y Nueva venta, y el pago se registra en la factura, no en el carrito."
          }
        }
      ]
    },
    {
      slug: "void-before-payment",
      question: {
        en: "How do I void a sale before payment, and what is released?",
        vi: "Làm sao hủy đơn trước khi thanh toán và những gì được giải phóng?",
        es: "¿Cómo anulo una venta antes del pago y qué se libera?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "After ORDER, use Cancel on the sale panel and confirm the void. The app cancels the order in the database, releases its stock reservation, and releases any discount code reserved on it. The tab returns to an editable state or a new sale, depending on where you were. This is a pre-payment void only; a paid sale must go through the refund process, where money and stock reversal are handled separately.",
            vi: "Sau khi bấm ORDER, dùng Cancel trên bảng bán và xác nhận hủy. Ứng dụng hủy đơn trong cơ sở dữ liệu, giải phóng lượng tồn đã giữ và trả lại mã giảm giá đã giữ trên đơn. Thẻ quay về trạng thái sửa được hoặc đơn mới, tùy vị trí. Đây chỉ là hủy trước thanh toán; đơn đã thanh toán phải đi theo quy trình hoàn tiền, nơi việc hoàn tiền và hoàn tồn được xử lý riêng.",
            es: "Después del PEDIDO, use Cancelar en el panel de venta y confirme la anulación. La aplicación cancela el pedido en la base de datos, libera su reserva de stock y libera cualquier código de descuento reservado en él. La pestaña vuelve a un estado editable o una nueva venta, dependiendo de dónde estabas. Esta es una anulación de pago anticipado únicamente; una venta pagada debe pasar por el proceso de reembolso, donde el dinero y la reversión de acciones se manejan por separado."
          }
        }
      ]
    },
    {
      slug: "receipt-printing",
      question: {
        en: "How do I print a receipt, and what does it contain?",
        vi: "Làm sao in biên lai và biên lai gồm những gì?",
        es: "¿Cómo imprimo un recibo y qué contiene?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "After payment, choose Print Receipt; the app opens the browser print dialog with an 80 mm slip layout containing the branch, time, cashier, lines, subtotal, discount, tax, total, tender, and change. Only the slip is printed, not the whole application. This uses the browser and the operating system's printer, so a thermal receipt printer needs its own driver. There is no direct thermal-printer integration yet.",
            vi: "Sau khi thanh toán, chọn Print Receipt; ứng dụng mở hộp thoại in của trình duyệt với bố cục phiếu 80 mm gồm chi nhánh, thời gian, thu ngân, các dòng hàng, tạm tính, giảm giá, thuế, tổng, tiền nhận và tiền thừa. Chỉ phiếu được in, không in toàn bộ ứng dụng. Cách này dùng trình duyệt và máy in của hệ điều hành, nên máy in nhiệt cần driver riêng. Hiện chưa có tích hợp trực tiếp với máy in nhiệt.",
            es: "Después del pago, elija Imprimir recibo; la aplicación abre el cuadro de diálogo de impresión del navegador con un diseño de comprobante de 80 mm que contiene la sucursal, la hora, el cajero, las líneas, el subtotal, el descuento, los impuestos, el total, la oferta y el cambio. Sólo se imprime el comprobante, no toda la solicitud. Esto utiliza el navegador y la impresora del sistema operativo, por lo que una impresora térmica de recibos necesita su propio controlador. Aún no existe una integración directa con la impresora térmica."
          }
        }
      ]
    },
    {
      slug: "lock-terminal",
      question: {
        en: "How do I lock and unlock the terminal?",
        vi: "Làm sao khóa và mở khóa quầy?",
        es: "¿Cómo bloqueo y desbloqueo el terminal?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "Use Lock Terminal in the POS header. The lock is enforced by the server, not just by the screen, so checkout and payment return a locked response until someone unlocks it with a valid password. The cart stays behind the overlay, so a short break does not lose the sale. Unlocking requires the signed-in user's password and is recorded as a terminal action.",
            vi: "Dùng Lock Terminal ở đầu màn hình POS. Khóa được máy chủ thực thi, không chỉ trên màn hình, nên thao tác tạo đơn và thanh toán trả về trạng thái khóa cho đến khi có người mở bằng mật khẩu hợp lệ. Giỏ hàng vẫn nằm sau lớp phủ, nên nghỉ ngắn không làm mất đơn. Mở khóa cần mật khẩu của người đang đăng nhập và được ghi nhận là thao tác trên quầy.",
            es: "Utilice Lock Terminal en el encabezado del POS. El bloqueo lo aplica el servidor, no solo la pantalla, por lo que el pago y el pago devuelven una respuesta bloqueada hasta que alguien lo desbloquea con una contraseña válida. El carrito se queda detrás de la superposición, por lo que un breve descanso no hace perder la venta. El desbloqueo requiere la contraseña del usuario que inició sesión y se registra como una acción del terminal."
          }
        }
      ]
    },
    {
      slug: "pos-limits",
      status: "planned",
      question: {
        en: "What can’t I do in POS today?",
        vi: "Hiện tại POS chưa làm được những gì?",
        es: "¿Qué no puedo hacer hoy en TPV?"
      },
      answer: [
        {
          type: "p",
          text: {
            en: "POS is a checkout surface, not a full till manager. It does not refund or exchange a paid sale, open a cash drawer, count a float, close a cash shift, override a price, sell an open item, split one payment across methods, work offline, or drive a thermal printer directly. Paid refunds belong to the Refunds workflow, and cash/shift closing belongs to Store Manager. These are deliberate current limits, not hidden buttons, and each is tracked in the backlog.",
            vi: "POS là bề mặt thanh toán, không phải công cụ quản lý quầy đầy đủ. POS không hoàn tiền hay đổi hàng đã thanh toán, không mở ngăn kéo tiền, không đếm tiền đầu ca, không đóng ca tiền mặt, không sửa giá, không bán mặt hàng mở, không tách một khoản thanh toán qua nhiều phương thức, không hoạt động ngoại tuyến và không điều khiển trực tiếp máy in nhiệt. Hoàn tiền đã thanh toán thuộc quy trình Hoàn tiền, còn đóng ca/tiền mặt thuộc Store Manager. Đây là các giới hạn có chủ đích, không phải nút bị ẩn, và mỗi mục đều có trong backlog.",
            es: "El POS es una superficie de pago, no un administrador de caja llena. No reembolsa ni cambia una venta pagada, no abre una caja registradora, no cuenta un flotador, no cierra un turno de efectivo, no anula un precio, no vende un artículo abierto, no divide un pago entre métodos, no trabaja sin conexión ni maneja una impresora térmica directamente. Los reembolsos pagados pertenecen al flujo de trabajo de Reembolsos y el cierre de efectivo/turno pertenece al Gerente de tienda. Estos son límites actuales deliberados, no botones ocultos, y cada uno de ellos se rastrea en el trabajo pendiente."
          }
        }
      ]
    }
  ]
}
