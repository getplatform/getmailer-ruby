# frozen_string_literal: true

module Getmailer
  module Resources
    class Domains
      def initialize(client)
        @client = client
      end

      # List all domains
      #
      # @return [Hash] List of domains
      def list
        @client.get("/api/domains")
      end

      # Add a new domain
      #
      # @param domain [String] Domain name
      # @return [Hash] Domain with DNS records
      def create(domain:)
        @client.post("/api/domains", body: { domain: domain })
      end

      # Get domain by ID
      #
      # @param id [String] Domain ID
      # @return [Hash] Domain details
      def get(id)
        @client.get("/api/domains/#{id}")
      end

      # Delete a domain
      #
      # @param id [String] Domain ID
      # @return [Hash] Deletion result
      def delete(id)
        @client.delete("/api/domains/#{id}")
      end

      # Verify domain DNS records
      #
      # @param id [String] Domain ID
      # @return [Hash] Verification result
      def verify(id)
        @client.post("/api/domains/verify", body: { domainId: id })
      end

      # Get DMARC report
      #
      # @param id [String] Domain ID
      # @return [Hash] DMARC report
      def dmarc_report(id)
        @client.get("/api/domains/#{id}/dmarc")
      end

      # Get DMARC summary
      #
      # @param id [String] Domain ID
      # @param days [Integer] Number of days
      # @return [Hash] DMARC summary
      def dmarc_summary(id, days: 30)
        @client.get("/api/domains/#{id}/dmarc/summary", params: { days: days })
      end
    end
  end
end
