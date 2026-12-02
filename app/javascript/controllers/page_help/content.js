// Page Help registry — one entry per company page, keyed by the same key the
// sidebar uses (e.g. "company_tickets"). The panel is a signpost, not an
// article: purpose <= 20 words, <= 3 "how" bullets (<= 12 words each), 2-4
// links. Longer explanations belong in the FAQ, linked from the panel.
// Docs: docs/PAGE_HELP.md
export const PAGE_HELP = {
  company_tickets: {
    purpose: {
      en: "Ask Skyceer support for help and track every request until it is resolved.",
      vi: "Gửi yêu cầu hỗ trợ tới Skyceer và theo dõi mọi yêu cầu cho đến khi được giải quyết."
    },
    how: [
      {
        en: "New tickets start as Only me; switch to Everyone to share them.",
        vi: "Phiếu mới mặc định là Chỉ mình tôi; chuyển sang Mọi người để chia sẻ."
      },
      {
        en: "Support replies and status changes appear on the ticket.",
        vi: "Phản hồi của hỗ trợ và thay đổi trạng thái hiển thị trên phiếu."
      },
      {
        en: "Use Mine only to hide tickets raised by other employees.",
        vi: "Dùng Chỉ của tôi để ẩn phiếu do nhân viên khác tạo."
      }
    ],
    links: [
      {
        label: { en: "New Ticket", vi: "Tạo Phiếu Mới" },
        icon: "add",
        path: (companyId) => Helpers.new_company_company_ticket_path(companyId)
      },
      {
        label: { en: "Browse FAQ", vi: "Xem FAQ" },
        icon: "menu_book",
        path: (companyId) => Helpers.company_faq_path(companyId)
      },
      {
        label: { en: "Notifications", vi: "Thông báo" },
        icon: "notifications",
        path: (companyId) => Helpers.company_notifications_path(companyId)
      }
    ]
  }
}
