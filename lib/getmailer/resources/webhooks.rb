# frozen_string_literal: true

require "openssl"

module Getmailer
  module Resources
    class Webhooks
      SIGNATURE_HEADER = "X-Getmailer-Signature"
      TIMESTAMP_HEADER = "X-Getmailer-Timestamp"
      TOLERANCE = 300 # 5 minutes

      def initialize(client)
        @client = client
      end

      # List all webhooks
      #
      # @return [Hash] List of webhooks
      def list
        @client.get("/api/webhooks")
      end

      # Create a webhook
      #
      # @param url [String] Webhook URL
      # @param events [Array<String>] Events to subscribe to
      # @param enabled [Boolean] Whether webhook is enabled
      # @return [Hash] Created webhook with signing secret
      def create(url:, events:, enabled: true)
        @client.post("/api/webhooks", body: {
          url: url,
          events: events,
          enabled: enabled
        })
      end

      # Get webhook by ID
      #
      # @param id [String] Webhook ID
      # @return [Hash] Webhook details
      def get(id)
        @client.get("/api/webhooks/#{id}")
      end

      # Update a webhook
      #
      # @param id [String] Webhook ID
      # @param url [String] Webhook URL
      # @param events [Array<String>] Events
      # @param enabled [Boolean] Enabled status
      # @return [Hash] Updated webhook
      def update(id, **attributes)
        @client.patch("/api/webhooks/#{id}", body: attributes)
      end

      # Delete a webhook
      #
      # @param id [String] Webhook ID
      # @return [Hash] Deletion result
      def delete(id)
        @client.delete("/api/webhooks/#{id}")
      end

      # Get webhook deliveries
      #
      # @param id [String] Webhook ID
      # @param limit [Integer] Number of results
      # @return [Hash] Delivery history
      def deliveries(id, limit: 50)
        @client.get("/api/webhooks/#{id}/deliveries", params: { limit: limit })
      end

      # Verify webhook signature
      #
      # @param payload [String] Raw request body
      # @param signature [String] Signature from header
      # @param timestamp [String] Timestamp from header
      # @param secret [String] Webhook signing secret
      # @return [Boolean] Whether signature is valid
      def self.verify_signature(payload:, signature:, timestamp:, secret:)
        return false if payload.nil? || signature.nil? || timestamp.nil? || secret.nil?

        # Check timestamp
        ts = timestamp.to_i
        current_time = Time.now.to_i
        return false if (current_time - ts).abs > TOLERANCE

        # Calculate expected signature
        signed_payload = "#{timestamp}.#{payload}"
        expected = OpenSSL::HMAC.hexdigest("SHA256", secret, signed_payload)

        # Constant-time comparison
        secure_compare(signature, expected)
      end

      # Parse webhook event
      #
      # @param payload [String] Raw request body
      # @param signature [String] Signature from header
      # @param timestamp [String] Timestamp from header
      # @param secret [String] Webhook signing secret
      # @return [Hash] Parsed event
      # @raise [ValidationError] If signature is invalid
      def self.construct_event(payload:, signature:, timestamp:, secret:)
        unless verify_signature(
          payload: payload,
          signature: signature,
          timestamp: timestamp,
          secret: secret
        )
          raise ValidationError, "Invalid webhook signature"
        end

        JSON.parse(payload)
      end

      # Available webhook event types
      EVENTS = %w[
        email.sent
        email.delivered
        email.bounced
        email.complained
        email.opened
        email.clicked
        email.unsubscribed
        domain.verified
        domain.failed
      ].freeze

      private

      def self.secure_compare(a, b)
        return false unless a.bytesize == b.bytesize

        l = a.unpack("C*")
        r = b.unpack("C*")
        result = 0
        l.zip(r) { |x, y| result |= x ^ y }
        result.zero?
      end
    end
  end
end
