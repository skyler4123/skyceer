# frozen_string_literal: true

require "json"

# Picks the documentation entries that answer the current conversation.
#
# This is a routing call, not the answer: it sends a compact catalog plus the
# last few turns to the chat model and expects JSON ids. It never raises for a
# provider failure — an empty list makes Chatbot::Prompt fall back to the base
# rules and navigation map, which is a safe answer ("I don't have that, check
# Help Center") rather than a failed stream.
module Chatbot
  class Selector
    TIMEOUT_SECONDS = 4
    MAX_SELECTED = Chatbot::Catalog::MAX_SELECTED
    RECENT_MESSAGES = 4
    MESSAGE_CHARS = 500
    MAX_OUTPUT_TOKENS = 256

    class << self
      def call(messages:)
        conversation = normalize(messages)
        return [] if conversation.none? { |message| message[:role] == "user" }

        started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
        response = Ai::GeminiService.new(
          read_timeout: TIMEOUT_SECONDS,
          open_timeout: TIMEOUT_SECONDS
        ).call(
          messages: [ { role: "user", content: prompt(conversation) } ],
          model: Ai::Chat::Config::MODEL,
          temperature: 0.0,
          max_output_tokens: MAX_OUTPUT_TOKENS
        )
        ids = parse_ids(response[:text])

        Rails.logger.info(
          "[chatbot] selector ids=#{ids.join(',')} elapsed_ms=#{elapsed_ms(started)}"
        )
        ids
      rescue StandardError => error
        detail = error.is_a?(JSON::ParserError) ? "invalid JSON" : error.message
        Rails.logger.warn("[chatbot] selector failed: #{error.class}: #{detail}")
        []
      end

      private

      def normalize(messages)
        Array(messages).filter_map do |message|
          hash = message.respond_to?(:to_h) ? message.to_h : message
          next unless hash.is_a?(Hash)

          role = (hash[:role] || hash["role"]).to_s
          content = (hash[:content] || hash["content"]).to_s.strip
          next unless %w[user assistant].include?(role) && content.present?

          { role: role, content: content }
        end
      end

      def prompt(conversation)
        transcript = conversation.last(RECENT_MESSAGES).map do |message|
          "#{message[:role]}: #{message[:content].truncate(MESSAGE_CHARS)}"
        end

        <<~PROMPT
          You route questions to Skyceer product documentation.
          Choose at most #{MAX_SELECTED} catalog ids that answer the user's question, including every part of it.
          Use the recent conversation to resolve follow-ups such as "and how?" or "what about mobile?".
          The user may write in Vietnamese; match meaning, not words.
          If the user writes in Vietnamese or asks for a label/translation, include ui-labels so screen, button, and status names use the official translations.
          If no product page is relevant, return an empty list.
          Return strict JSON only: {"ids":["..."]}
          Do not explain, do not use markdown, and never invent an id.

          Catalog:
          #{Chatbot::Catalog.prompt_text}

          Recent conversation:
          #{transcript.join("\n")}
        PROMPT
      end

      def parse_ids(text)
        payload = text.to_s[/\{.*\}/m]
        return [] if payload.blank?

        parsed = JSON.parse(payload)
        raw = parsed["ids"] || parsed["pages"] || parsed["entries"] || parsed[:ids]
        return [] unless raw.is_a?(Array)

        Chatbot::Catalog.fetch(raw.map(&:to_s)).map(&:id)
      end

      def elapsed_ms(started)
        ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1000).round
      end
    end
  end
end
