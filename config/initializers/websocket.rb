# config/initializers/websocket.rb

# We define it as a clean, structured Module/Class bound directly to the WEBSOCKET constant
class WEBSOCKET
  CLIENT = Cent::Client.new(
    api_key: CENTRIFUGO_API_KEY,
    api_endpoint: CENTRIFUGO_ENDPOINT
  )

  # Cent 5 signs tokens directly. HS256 matches Centrifugo's
  # client.token.hmac_secret_key. The browser client has no getToken refresh
  # callback, so keep the existing non-expiring token behavior explicitly.
  TOKEN_KEY = Cent::Token::Key.hmac(CENTRIFUGO_TOKEN_HMAC_SECRET_KEY)
  TOKEN_EXPIRES_AT = :never

  # --- Unified Event Types (Registry) ---
  # Convention: key == value — the wire string is identical to the symbol key,
  # so only one string needs to be remembered/declared per event.
  EVENTS = {
    test: "test",
    top_up_completed: "top_up_completed",
    pos_payment_completed: "pos_payment_completed",
    notification_created: "notification_created",
    company_ticket_created: "company_ticket_created",
    company_ticket_commented: "company_ticket_commented",
    company_ticket_status_changed: "company_ticket_status_changed",
    ticket_created: "ticket_created",
    ticket_commented: "ticket_commented",
    ticket_workflow_step_changed: "ticket_workflow_step_changed",
    ticket_assigned: "ticket_assigned",
    import_progress: "import_progress",
    import_finished: "import_finished"
  }.freeze

  class << self
    # --- Channel Generator (Source of Truth) ---
    # Format: "<model_name>_<id>" e.g. "company_<uuid>", "user_<uuid>".
    def channel_name(model_name, id)
      return nil unless model_name && id
      "#{model_name.to_s.downcase}_#{id}"
    end

    # --- Secure Publishing with Envelope Verification ---
    def publish_event(channel:, event_key:, data: {})
      event_name = EVENTS[event_key.to_sym]
      raise "Unregistered websocket event key: [#{event_key}]" unless event_name

      envelope = {
        event: event_name,
        id: data[:id], # Target resource UUID tracking
        payload: data.except(:id)
      }

      CLIENT.publish(channel: channel, data: envelope)
    rescue Cent::ApiError, Cent::HTTPError, Cent::NetworkError, Cent::TimeoutError => e
      # Preserve the previous fire-and-forget behavior: a broker outage must not
      # fail the business action that triggered the event. InvalidRequestError
      # and InvalidConfigError still surface because those are programming bugs.
      Rails.logger.warn(
        "[WEBSOCKET] publish failed on #{channel} (#{event_key}): #{e.class}: #{e.message}"
      )
      false
    end

    # --- Connectivity Check ---
    def ping
      CLIENT.info.nodes.any? { |node| node.version.present? }
    rescue StandardError
      false
    end

    # --- Core Connection Token Handshake ---
    def token(sub:, channels:)
      Cent::Token.connection(
        TOKEN_KEY,
        user: sub.to_s,
        channels: Array(channels),
        expires_at: TOKEN_EXPIRES_AT
      )
    end

    # Test WEBSOCKET, make sure use the valid and same channel. FE must run this code to subscribe
    # window.WEBSOCKET.subscribe(window.WEBSOCKET.channelName("company", currentCompany().id), "test", (data) => {
    #   console.log(data)
    # })
    def test(model_name, id)
      publish_event(
        channel: WEBSOCKET.channel_name(model_name, id),
        event_key: :test,
        data: {
          project: SYSTEM_NAME,
          project_type: "ERP"
        }
      )
    end
  end
end
