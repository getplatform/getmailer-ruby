# frozen_string_literal: true

module Getmailer
  module Resources
    class Validation
      def initialize(client)
        @client = client
      end

      # Validate a single email
      #
      # @param email [String] Email to validate
      # @return [Hash] Validation result with risk score
      def validate(email)
        @client.post("/api/validate", body: { email: email })
      end

      # Validate multiple emails
      #
      # @param emails [Array<String>] Emails to validate
      # @return [Hash] Batch validation results
      def validate_batch(emails)
        @client.post("/api/validation/batch", body: { emails: emails })
      end

      # Get validation history
      #
      # @param limit [Integer] Number of results
      # @return [Hash] Validation history
      def history(limit: 50)
        @client.get("/api/validation", params: { limit: limit })
      end

      # Validate email syntax only (no network calls)
      #
      # @param email [String] Email to validate
      # @return [Boolean] Whether syntax is valid
      def self.valid_syntax?(email)
        return false if email.nil? || email.empty?

        # RFC 5322 simplified regex
        pattern = /\A[a-zA-Z0-9.!#$%&'*+\/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*\z/

        !!(email =~ pattern)
      end

      # Check if email is from a disposable domain
      # Note: This is a client-side check with common domains
      #
      # @param email [String] Email to check
      # @return [Boolean] Whether domain is disposable
      def self.disposable?(email)
        return false unless valid_syntax?(email)

        domain = email.split("@").last&.downcase
        DISPOSABLE_DOMAINS.include?(domain)
      end

      # Check if email is a role account
      #
      # @param email [String] Email to check
      # @return [Boolean] Whether email is a role account
      def self.role_account?(email)
        return false unless valid_syntax?(email)

        local_part = email.split("@").first&.downcase
        ROLE_ACCOUNTS.include?(local_part)
      end

      ROLE_ACCOUNTS = %w[
        admin administrator postmaster webmaster hostmaster
        abuse noreply no-reply mailer-daemon info support
        sales marketing contact hello hi team
      ].freeze

      DISPOSABLE_DOMAINS = %w[
        tempmail.com throwaway.email mailinator.com guerrillamail.com
        10minutemail.com trashmail.com fakeinbox.com temp-mail.org
        yopmail.com sharklasers.com spam4.me grr.la dispostable.com
        mytemp.email tmpmail.org dropmail.me mohmal.com tempail.com
        tempr.email emailondeck.com getnada.com maildrop.cc mailnesia.com
        mintemail.com temp-mail.ru fakemailgenerator.com tempmailo.com
      ].freeze
    end
  end
end
