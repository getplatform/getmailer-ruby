# frozen_string_literal: true

module Getmailer
  module Resources
    class Suppression
      def initialize(client)
        @client = client
      end

      # List suppressed emails
      #
      # @param limit [Integer] Number of results
      # @param cursor [String] Pagination cursor
      # @param reason [String] Filter by reason (bounce, complaint, unsubscribe, manual)
      # @return [Hash] List of suppressed emails
      def list(limit: 50, cursor: nil, reason: nil)
        params = { limit: limit, cursor: cursor, reason: reason }.compact
        @client.get("/api/suppression", params: params)
      end

      # Add email to suppression list
      #
      # @param email [String] Email to suppress
      # @param reason [String] Suppression reason
      # @return [Hash] Suppression entry
      def add(email:, reason: "manual")
        @client.post("/api/suppression", body: {
          email: email,
          reason: reason
        })
      end

      # Add multiple emails to suppression list
      #
      # @param emails [Array<String>] Emails to suppress
      # @param reason [String] Suppression reason
      # @return [Hash] Bulk result
      def add_bulk(emails:, reason: "manual")
        @client.post("/api/suppression", body: {
          emails: emails,
          reason: reason
        })
      end

      # Check if email is suppressed
      #
      # @param email [String] Email to check
      # @return [Hash] Suppression status
      def check(email)
        @client.get("/api/suppression", params: { email: email })
      end

      # Remove email from suppression list
      #
      # @param email [String] Email to remove
      # @return [Hash] Removal result
      def remove(email)
        @client.delete("/api/suppression/#{email}")
      end

      # Get suppression statistics
      #
      # @return [Hash] Suppression stats by reason
      def stats
        @client.get("/api/suppression/stats")
      end
    end
  end
end
