// Legal document content (Privacy Policy + Terms of Service), EN/VI.
// Loaded only by the legal/privacy and legal/terms page controllers — keep
// long legal copy here, out of the global dictionary. LEGAL_POLICY_VERSION
// must match PRIVACY_POLICY_VERSION / TERMS_POLICY_VERSION in
// config/initializers/constants.rb (guarded by spec).
// Facts confirmed by the owner 2026-12-10: no postal address published
// (skyceer.com), privacy contact pkphung2001@gmail.com, hosting on
// DigitalOcean (Singapore), storage on Cloudflare R2, AI on Google Gemini,
// Google sign-in, no analytics/marketing trackers, laws of Vietnam govern,
// retention schedule in the Privacy Policy (90-day purge/backup overwrite).

export const LEGAL_POLICY_VERSION = "2026-12-10-v1";

const en = {
  privacy: {
    title: "Privacy Policy",
    updated: "Effective 10 December 2026 · Version 2026-12-10-v1",
    summaryTitle: "The short version",
    summary: [
      "We collect the account and company data you give us, the employee and customer data your company puts into Skyceer, and basic usage data needed to run the service.",
      "We use it to run your workspace, process payroll and operations you set up, keep the service secure, and — only if you opt in — send marketing messages.",
      "Your company's employee and customer data belongs to your company: you decide why it is processed, and we process it on your instructions as your processor. We never sell personal data.",
      "You can view and change your marketing consent in the Privacy Center at any time, and ask us to access, fix, or delete your account data."
    ],
    sections: [
      {
        heading: "Who we are",
        body: [
          "Skyceer Technologies Inc. (skyceer.com) operates Skyceer. For data about your own account, we are the data controller. For data your company stores about its employees and customers, your company is the controller and we act as its processor. Questions about this policy: pkphung2001@gmail.com."
        ]
      },
      {
        heading: "What we collect",
        body: [
          "Account data: name, email, phone number, avatar, and sign-in information (including Google sign-in details if you use it).",
          "Company data you enter: employees, customers, suppliers, and the people records in profiles and custom fields — which may include salary, bank account, and tax identifiers when your company chooses to store them.",
          "Usage and technical data: pages and actions in the app, device/browser information, the language you choose, and security logs.",
          "Messages you send us, including AI assistant questions (see “AI assistant” below)."
        ]
      },
      {
        heading: "Why we process it",
        body: [
          "To provide the service you signed up for: running your workspace, working out payroll and attendance, processing orders, and storing your files.",
          "To run and secure Skyceer: authentication, permission checks, fraud and abuse prevention, and audit logs.",
          "To communicate with you about your account and service changes. Marketing messages are sent only with your separate, optional consent, which you can withdraw anytime in the Privacy Center.",
          "Where your company entered sensitive data (for example salary or bank details), we process it only on your company's instructions to run the features your company configured."
        ]
      },
      {
        heading: "Sharing and service providers",
        body: [
          "We do not sell personal data. We share limited data with service providers that help us run Skyceer: Google (sign-in), DigitalOcean (hosting, in Singapore), Cloudflare R2 (file storage), and Google Gemini (AI assistant). Some processing may occur outside Vietnam; where required we complete the applicable transfer assessment.",
          "We may disclose data where the law requires it, or to protect users and the service from fraud and abuse."
        ]
      },
      {
        heading: "AI assistant",
        body: [
          "Questions you send to the AI assistant are transmitted to our AI provider to generate answers and are recorded so we can review and improve the product. The assistant cannot see your company data. Please do not paste personal or sensitive information (such as bank details or identity numbers) into the AI assistant."
        ]
      },
      {
        heading: "Retention and deletion",
        body: [
          "We keep account and company data while your account or company is active. When you delete data, it is permanently purged or anonymised within 90 days, including from our search indexes; backups are overwritten within 90 days. We keep consent records while your account is active and afterwards for as long as needed to evidence your consent under applicable law. Some records (for example invoices and payroll history) may be kept longer where tax or accounting law requires it."
        ]
      },
      {
        heading: "Your rights",
        body: [
          "Subject to applicable law, you may ask us to access, correct, export, restrict, or delete your personal data, and to withdraw consent where processing relied on it. Signed-in users can manage marketing consent in the Privacy Center. To exercise other rights, contact pkphung2001@gmail.com; we may need to verify your identity first. If your data was entered by your company (for example you are an employee of a Skyceer customer), your company controls that data — we will direct your request to them and help them fulfil it."
        ]
      },
      {
        heading: "Security",
        body: [
          "We protect data with encrypted connections (TLS), company-scoped access controls and role-based permissions, and audit logging of sensitive actions. No system is completely secure; if we discover a breach affecting your data we will notify you and the authorities as the law requires."
        ]
      },
      {
        heading: "Cookies and similar storage",
        body: [
          "We use strictly necessary storage only: to keep you signed in, remember your language and display preferences (such as dark mode), and keep your workspace data in sync. We do not use advertising, analytics, or marketing trackers."
        ]
      },
      {
        heading: "Changes to this policy",
        body: [
          "We will update the version and date above when this policy changes. Material changes will be announced in the app, and continued use after the effective date means you accept the updated policy. The consent record we keep shows which version you accepted and when."
        ]
      }
    ]
  },
  terms: {
    title: "Terms of Service",
    updated: "Effective 10 December 2026 · Version 2026-12-10-v1",
    summaryTitle: "The short version",
    summary: [
      "You get a Skyceer account and workspace to run your business operations. Your company is responsible for the people data it puts into Skyceer.",
      "Keep your account secure, use Skyceer legally, and don't misuse the service or other people's data.",
      "Usage charges, where they apply, are shown in the app before you confirm paid actions."
    ],
    sections: [
      {
        heading: "Your account",
        body: [
          "You must provide accurate information and keep your credentials secret. You are responsible for activity under your account. Tell us immediately if you suspect unauthorised access, and use a strong, unique password."
        ]
      },
      {
        heading: "Your company and your data",
        body: [
          "As a Skyceer customer company, you are the controller of the personal data of your employees and customers that you store in Skyceer, and you are responsible for having a lawful basis to collect and process it. We process that data on your instructions to provide the service, as described in the Privacy Policy. You are responsible for the permissions you grant your team members."
        ]
      },
      {
        heading: "Acceptable use",
        body: [
          "Do not use Skyceer for unlawful purposes; do not upload data you have no right to process; do not attempt to access other companies' data, disrupt the service, or reverse-engineer it except where the law allows. Do not sell or buy personal data obtained through Skyceer."
        ]
      },
      {
        heading: "Charges and credits",
        body: [
          "Some actions in Skyceer consume prepaid credits or are charged under the plan shown in the app. Prices and rates are displayed before you confirm a paid action and may change with notice in the app."
        ]
      },
      {
        heading: "Availability and changes",
        body: [
          "We work to keep Skyceer available but do not guarantee uninterrupted service. We may change features, and we will announce material changes in the app where practical."
        ]
      },
      {
        heading: "Liability",
        body: [
          "To the maximum extent the law allows, Skyceer is not liable for indirect or consequential losses arising from use of the service. Nothing in these terms limits liability that cannot legally be limited. These terms are governed by the laws of Vietnam."
        ]
      },
      {
        heading: "Changes and contact",
        body: [
          "These terms are versioned above; material changes will be announced in the app and continued use counts as acceptance of the updated terms. Questions: pkphung2001@gmail.com."
        ]
      }
    ]
  }
};

const vi = {
  privacy: {
    title: "Chính sách quyền riêng tư",
    updated: "Hiệu lực từ ngày 10 tháng 12 năm 2026 · Phiên bản 2026-12-10-v1",
    summaryTitle: "Tóm tắt ngắn gọn",
    summary: [
      "Chúng tôi thu thập dữ liệu tài khoản và công ty bạn cung cấp, dữ liệu nhân viên và khách hàng mà công ty bạn đưa vào Skyceer, cùng dữ liệu sử dụng cơ bản để vận hành dịch vụ.",
      "Chúng tôi dùng dữ liệu để vận hành không gian làm việc của bạn, xử lý bảng lương và vận hành bạn thiết lập, bảo mật dịch vụ, và — chỉ khi bạn đồng ý — gửi thông điệp tiếp thị.",
      "Dữ liệu nhân viên và khách hàng của công ty bạn thuộc về công ty bạn: công ty bạn quyết định lý do xử lý, còn chúng tôi xử lý theo chỉ dẫn của công ty bạn với vai trò bên xử lý. Chúng tôi không bao giờ bán dữ liệu cá nhân.",
      "Bạn có thể xem và thay đổi lựa chọn tiếp thị trong Trung tâm quyền riêng tư bất cứ lúc nào, và yêu cầu chúng tôi truy cập, chỉnh sửa hoặc xóa dữ liệu tài khoản của bạn."
    ],
    sections: [
      {
        heading: "Chúng tôi là ai",
        body: [
          "Skyceer Technologies Inc. (skyceer.com) vận hành Skyceer. Đối với dữ liệu về tài khoản của chính bạn, chúng tôi là bên kiểm soát dữ liệu. Đối với dữ liệu công ty bạn lưu về nhân viên và khách hàng, công ty bạn là bên kiểm soát, còn chúng tôi xử lý theo chỉ dẫn với vai trò bên xử lý. Liên hệ về chính sách này: pkphung2001@gmail.com."
        ]
      },
      {
        heading: "Chúng tôi thu thập gì",
        body: [
          "Dữ liệu tài khoản: họ tên, email, số điện thoại, ảnh đại diện và thông tin đăng nhập (bao gồm thông tin đăng nhập Google nếu bạn dùng).",
          "Dữ liệu công ty bạn nhập: nhân viên, khách hàng, nhà cung cấp và hồ sơ cá nhân trong hồ sơ và trường tùy chỉnh — có thể bao gồm lương, tài khoản ngân hàng và mã số thuế khi công ty bạn chọn lưu trữ.",
          "Dữ liệu sử dụng và kỹ thuật: các trang và thao tác trong ứng dụng, thông tin thiết bị/trình duyệt, ngôn ngữ bạn chọn và nhật ký bảo mật.",
          "Tin nhắn bạn gửi cho chúng tôi, bao gồm câu hỏi gửi trợ lý AI (xem “Trợ lý AI” bên dưới)."
        ]
      },
      {
        heading: "Vì sao chúng tôi xử lý",
        body: [
          "Để cung cấp dịch vụ bạn đã đăng ký: vận hành không gian làm việc, tính bảng lương và chấm công, xử lý đơn hàng và lưu trữ tệp của bạn.",
          "Để vận hành và bảo mật Skyceer: xác thực, kiểm tra quyền, phòng chống gian lận và lạm dụng, nhật ký kiểm toán.",
          "Để liên lạc với bạn về tài khoản và thay đổi dịch vụ. Thông điệp tiếp thị chỉ được gửi khi có đồng ý riêng, tùy chọn của bạn, và bạn có thể rút lại bất cứ lúc nào trong Trung tâm quyền riêng tư.",
          "Khi công ty bạn đã nhập dữ liệu nhạy cảm (ví dụ lương hoặc thông tin ngân hàng), chúng tôi chỉ xử lý theo chỉ dẫn của công ty bạn để vận hành các tính năng công ty bạn đã cấu hình."
        ]
      },
      {
        heading: "Chia sẻ và nhà cung cấp dịch vụ",
        body: [
          "Chúng tôi không bán dữ liệu cá nhân. Chúng tôi chia sẻ dữ liệu giới hạn với các nhà cung cấp dịch vụ hỗ trợ vận hành Skyceer: Google (đăng nhập), DigitalOcean (lưu trữ máy chủ, tại Singapore), Cloudflare R2 (lưu trữ tệp), và Google Gemini (trợ lý AI). Một số việc xử lý có thể diễn ra ngoài Việt Nam; khi cần thiết chúng tôi sẽ hoàn thành đánh giá chuyển giao dữ liệu theo quy định.",
          "Chúng tôi có thể tiết lộ dữ liệu khi pháp luật yêu cầu, hoặc để bảo vệ người dùng và dịch vụ khỏi gian lận và lạm dụng."
        ]
      },
      {
        heading: "Trợ lý AI",
        body: [
          "Câu hỏi bạn gửi cho trợ lý AI được chuyển tới nhà cung cấp AI của chúng tôi để tạo câu trả lời và được ghi lại để chúng tôi đánh giá và cải thiện sản phẩm. Trợ lý không thể xem dữ liệu công ty của bạn. Vui lòng không dán thông tin cá nhân hoặc nhạy cảm (như thông tin ngân hàng hay số định danh) vào trợ lý AI."
        ]
      },
      {
        heading: "Lưu giữ và xóa dữ liệu",
        body: [
          "Chúng tôi giữ dữ liệu tài khoản và công ty khi tài khoản hoặc công ty còn hoạt động. Khi bạn xóa dữ liệu, dữ liệu sẽ bị xóa vĩnh viễn hoặc ẩn danh trong vòng 90 ngày, bao gồm cả trong công cụ tìm kiếm; bản sao lưu được ghi đè trong vòng 90 ngày. Chúng tôi lưu hồ sơ đồng ý khi tài khoản còn hoạt động và sau đó trong thời gian cần thiết để chứng minh sự đồng ý của bạn theo pháp luật. Một số hồ sơ (ví dụ hóa đơn và lịch sử bảng lương) có thể được giữ lâu hơn khi pháp luật thuế hoặc kế toán yêu cầu."
        ]
      },
      {
        heading: "Quyền của bạn",
        body: [
          "Theo pháp luật áp dụng, bạn có thể yêu cầu chúng tôi truy cập, chỉnh sửa, xuất, hạn chế hoặc xóa dữ liệu cá nhân của bạn, và rút lại sự đồng ý khi việc xử lý dựa trên đồng ý. Người dùng đã đăng nhập có thể quản lý lựa chọn tiếp thị trong Trung tâm quyền riêng tư. Để thực hiện các quyền khác, hãy liên hệ pkphung2001@gmail.com; chúng tôi có thể cần xác minh danh tính của bạn trước. Nếu dữ liệu của bạn do công ty bạn nhập (ví dụ bạn là nhân viên của khách hàng Skyceer), công ty bạn kiểm soát dữ liệu đó — chúng tôi sẽ chuyển yêu cầu của bạn tới công ty và hỗ trợ họ thực hiện."
        ]
      },
      {
        heading: "Bảo mật",
        body: [
          "Chúng tôi bảo vệ dữ liệu bằng kết nối được mã hóa (TLS), kiểm soát truy cập theo công ty và phân quyền theo vai trò, cùng nhật ký kiểm toán cho các thao tác nhạy cảm. Không hệ thống nào hoàn toàn an toàn; nếu phát hiện vi phạm ảnh hưởng đến dữ liệu của bạn, chúng tôi sẽ thông báo cho bạn và cơ quan chức năng theo yêu cầu của pháp luật."
        ]
      },
      {
        heading: "Cookie và lưu trữ tương tự",
        body: [
          "Chúng tôi chỉ dùng lưu trữ thực sự cần thiết: để giữ bạn đăng nhập, ghi nhớ ngôn ngữ và tùy chọn hiển thị (như chế độ tối), và đồng bộ dữ liệu không gian làm việc. Chúng tôi không dùng trình theo dõi quảng cáo, phân tích hay tiếp thị."
        ]
      },
      {
        heading: "Thay đổi chính sách này",
        body: [
          "Chúng tôi cập nhật phiên bản và ngày ở trên khi chính sách thay đổi. Thay đổi đáng kể sẽ được thông báo trong ứng dụng, và việc tiếp tục sử dụng sau ngày hiệu lực đồng nghĩa bạn chấp nhận chính sách đã cập nhật. Hồ sơ đồng ý chúng tôi lưu cho thấy bạn đã chấp nhận phiên bản nào và khi nào."
        ]
      }
    ]
  },
  terms: {
    title: "Điều khoản dịch vụ",
    updated: "Hiệu lực từ ngày 10 tháng 12 năm 2026 · Phiên bản 2026-12-10-v1",
    summaryTitle: "Tóm tắt ngắn gọn",
    summary: [
      "Bạn nhận được tài khoản và không gian làm việc Skyceer để vận hành doanh nghiệp. Công ty bạn chịu trách nhiệm về dữ liệu cá nhân mà công ty đưa vào Skyceer.",
      "Hãy giữ tài khoản an toàn, sử dụng Skyceer hợp pháp và không lạm dụng dịch vụ hay dữ liệu của người khác.",
      "Phí sử dụng, nếu có, được hiển thị trong ứng dụng trước khi bạn xác nhận các thao tác trả phí."
    ],
    sections: [
      {
        heading: "Tài khoản của bạn",
        body: [
          "Bạn phải cung cấp thông tin chính xác và giữ thông tin đăng nhập bí mật. Bạn chịu trách nhiệm về hoạt động dưới tài khoản của mình. Hãy thông báo cho chúng tôi ngay nếu nghi ngờ truy cập trái phép, và dùng mật khẩu mạnh, duy nhất."
        ]
      },
      {
        heading: "Công ty của bạn và dữ liệu của bạn",
        body: [
          "Với vai trò công ty khách hàng Skyceer, bạn là bên kiểm soát dữ liệu cá nhân của nhân viên và khách hàng mà bạn lưu trong Skyceer, và bạn chịu trách nhiệm có cơ sở pháp lý để thu thập và xử lý dữ liệu đó. Chúng tôi xử lý dữ liệu đó theo chỉ dẫn của bạn để cung cấp dịch vụ, như mô tả trong Chính sách quyền riêng tư. Bạn chịu trách nhiệm về quyền bạn cấp cho thành viên trong nhóm."
        ]
      },
      {
        heading: "Sử dụng hợp lệ",
        body: [
          "Không sử dụng Skyceer cho mục đích bất hợp pháp; không tải lên dữ liệu bạn không có quyền xử lý; không cố truy cập dữ liệu của công ty khác, phá rối dịch vụ hoặc đảo ngược kỹ thuật dịch vụ trừ khi pháp luật cho phép. Không mua bán dữ liệu cá nhân thu được qua Skyceer."
        ]
      },
      {
        heading: "Phí và tín dụng",
        body: [
          "Một số thao tác trong Skyceer tiêu tốn tín dụng trả trước hoặc được tính phí theo gói hiển thị trong ứng dụng. Giá và tỷ lệ được hiển thị trước khi bạn xác nhận thao tác trả phí và có thể thay đổi với thông báo trong ứng dụng."
        ]
      },
      {
        heading: "Tính sẵn sàng và thay đổi",
        body: [
          "Chúng tôi nỗ lực duy trì Skyceer hoạt động liên tục nhưng không đảm bảo dịch vụ không gián đoạn. Chúng tôi có thể thay đổi tính năng và sẽ thông báo thay đổi đáng kể trong ứng dụng khi khả thi."
        ]
      },
      {
        heading: "Trách nhiệm pháp lý",
        body: [
          "Trong giới hạn tối đa pháp luật cho phép, Skyceer không chịu trách nhiệm cho thiệt hại gián tiếp hoặc hệ quả phát sinh từ việc sử dụng dịch vụ. Không điều khoản nào trong này giới hạn trách nhiệm không thể giới hạn theo pháp luật. Các điều khoản này chịu sự điều chỉnh của pháp luật Việt Nam."
        ]
      },
      {
        heading: "Thay đổi và liên hệ",
        body: [
          "Các điều khoản này được gắn phiên bản ở trên; thay đổi đáng kể sẽ được thông báo trong ứng dụng và việc tiếp tục sử dụng được coi là chấp nhận điều khoản đã cập nhật. Câu hỏi: pkphung2001@gmail.com."
        ]
      }
    ]
  }
};

export const legalContent = (locale, policyKey) => {
  const catalog = locale === "vi" ? vi : en;
  return catalog[policyKey] || catalog.privacy;
};

// Shared Shell-First renderer for /privacy and /terms.
export const legalPageHTML = (doc, otherDoc, otherHref, signInLabel) => `
  <div class="min-h-screen bg-background">
    <div class="mx-auto w-full max-w-3xl px-4 py-10 md:py-14">
      <a class="mb-6 flex items-center gap-2 cursor-pointer" href="/">
        <img alt="Skyceer Logo" class="h-8 w-auto object-contain" src="/icon.svg">
        <span class="text-lg font-bold tracking-tight text-foreground">Skyceer</span>
      </a>
      <div class="rounded-xl border border-line bg-card p-6 shadow-sm md:p-10">
        <h1 class="text-2xl font-bold text-foreground md:text-3xl">${doc.title}</h1>
        <p class="mt-2 text-sm text-muted-foreground">${doc.updated}</p>
        <div class="mt-6 rounded-lg border border-line bg-muted p-4 md:p-5">
          <h2 class="text-sm font-bold text-foreground">${doc.summaryTitle}</h2>
          <ul class="mt-3 list-disc space-y-2 pl-5 text-sm text-foreground">
            ${doc.summary.map((line) => `<li>${line}</li>`).join("")}
          </ul>
        </div>
        ${doc.sections.map((section) => `
          <section class="mt-8">
            <h2 class="text-base font-bold text-foreground">${section.heading}</h2>
            ${section.body.map((paragraph) => `<p class="mt-2 text-sm leading-6 text-muted-foreground">${paragraph}</p>`).join("")}
          </section>
        `).join("")}
        <div class="mt-10 flex flex-wrap gap-4 border-t border-line pt-6">
          <a class="text-sm font-medium text-primary hover:underline cursor-pointer" href="${otherHref}">${otherDoc.title}</a>
          <a class="text-sm font-medium text-primary hover:underline cursor-pointer" href="/sign_in">${signInLabel}</a>
        </div>
      </div>
      <p class="mt-6 text-center text-sm text-muted-foreground">© ${new Date().getFullYear()} Skyceer Technologies Inc.</p>
    </div>
  </div>
`;
