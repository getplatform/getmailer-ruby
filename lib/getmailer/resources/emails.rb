# frozen_string_literal: true

module Getmailer
  module Resources
    class Emails
      def initialize(client)
        @client = client
      end

      # Send a single email
      #
      # @param to [String, Array<String>] Recipient email(s)
      # @param from [String] Sender email
      # @param subject [String] Email subject
      # @param html [String] HTML content
      # @param text [String] Plain text content
      # @param reply_to [String] Reply-to address
      # @param cc [Array<String>] CC recipients
      # @param bcc [Array<String>] BCC recipients
      # @param headers [Hash] Custom headers
      # @param attachments [Array<Hash>] File attachments
      # @param tags [Array<String>] Email tags
      # @param metadata [Hash] Custom metadata
      # @return [Hash] Send result with email ID
      def send(to:, from:, subject:, html: nil, text: nil, **options)
        body = {
          to: Array(to),
          from: from,
          subject: subject,
          html: html,
          text: text
        }.merge(options).compact

        @client.post("/api/emails", body: body)
      end

      # Send multiple emails in a batch
      #
      # @param emails [Array<Hash>] Array of email objects
      # @return [Hash] Batch result with batch ID
      def send_batch(emails)
        @client.post("/api/batch", body: { emails: emails })
      end

      # Get email by ID
      #
      # @param id [String] Email ID
      # @return [Hash] Email details
      def get(id)
        @client.get("/api/emails/#{id}")
      end

      # List emails
      #
      # @param limit [Integer] Number of results
      # @param cursor [String] Pagination cursor
      # @param status [String] Filter by status
      # @return [Hash] List of emails
      def list(limit: 50, cursor: nil, status: nil)
        params = { limit: limit, cursor: cursor, status: status }.compact
        @client.get("/api/emails", params: params)
      end

      # Schedule an email for later
      #
      # @param id [String] Email ID
      # @param send_at [Time, String] Scheduled send time (ISO 8601)
      # @return [Hash] Schedule result
      def schedule(id, send_at:)
        send_at_str = send_at.is_a?(Time) ? send_at.iso8601 : send_at
        @client.post("/api/emails/#{id}/schedule", body: { sendAt: send_at_str })
      end

      # Cancel a scheduled email
      #
      # @param id [String] Email ID
      # @return [Hash] Cancellation result
      def cancel(id)
        @client.delete("/api/emails/#{id}/schedule")
      end

      # Get batch status
      #
      # @param batch_id [String] Batch ID
      # @return [Hash] Batch status
      def batch_status(batch_id)
        @client.get("/api/batch/#{batch_id}")
      end
    end
  end
end
