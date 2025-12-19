# frozen_string_literal: true

module Getmailer
  module Resources
    class Audiences
      def initialize(client)
        @client = client
      end

      # List all audiences
      #
      # @return [Hash] List of audiences
      def list
        @client.get("/api/audiences")
      end

      # Create an audience
      #
      # @param name [String] Audience name
      # @return [Hash] Created audience
      def create(name:)
        @client.post("/api/audiences", body: { name: name })
      end

      # Get audience by ID
      #
      # @param id [String] Audience ID
      # @return [Hash] Audience details
      def get(id)
        @client.get("/api/audiences/#{id}")
      end

      # Update an audience
      #
      # @param id [String] Audience ID
      # @param name [String] New name
      # @return [Hash] Updated audience
      def update(id, name:)
        @client.patch("/api/audiences/#{id}", body: { name: name })
      end

      # Delete an audience
      #
      # @param id [String] Audience ID
      # @return [Hash] Deletion result
      def delete(id)
        @client.delete("/api/audiences/#{id}")
      end

      # List contacts in an audience
      #
      # @param audience_id [String] Audience ID
      # @param limit [Integer] Number of results
      # @param cursor [String] Pagination cursor
      # @return [Hash] List of contacts
      def contacts(audience_id, limit: 50, cursor: nil)
        params = { limit: limit, cursor: cursor }.compact
        @client.get("/api/audiences/#{audience_id}/contacts", params: params)
      end

      # Add contact to audience
      #
      # @param audience_id [String] Audience ID
      # @param email [String] Contact email
      # @param first_name [String] First name
      # @param last_name [String] Last name
      # @param custom_fields [Hash] Custom fields
      # @return [Hash] Created contact
      def add_contact(audience_id, email:, first_name: nil, last_name: nil, custom_fields: nil)
        @client.post("/api/audiences/#{audience_id}/contacts", body: {
          email: email,
          firstName: first_name,
          lastName: last_name,
          customFields: custom_fields
        }.compact)
      end

      # Update a contact
      #
      # @param audience_id [String] Audience ID
      # @param contact_id [String] Contact ID
      # @param attributes [Hash] Attributes to update
      # @return [Hash] Updated contact
      def update_contact(audience_id, contact_id, **attributes)
        @client.patch("/api/audiences/#{audience_id}/contacts/#{contact_id}", body: attributes)
      end

      # Remove contact from audience
      #
      # @param audience_id [String] Audience ID
      # @param contact_id [String] Contact ID
      # @return [Hash] Deletion result
      def remove_contact(audience_id, contact_id)
        @client.delete("/api/audiences/#{audience_id}/contacts/#{contact_id}")
      end

      # Get engagement stats
      #
      # @param id [String] Audience ID
      # @return [Hash] Engagement statistics
      def engagement_stats(id)
        @client.get("/api/audiences/#{id}/engagement-stats")
      end

      # Run list hygiene
      #
      # @param id [String] Audience ID
      # @return [Hash] Hygiene results
      def run_hygiene(id)
        @client.post("/api/audiences/#{id}/hygiene")
      end

      # Get inactive contacts
      #
      # @param id [String] Audience ID
      # @param days [Integer] Days of inactivity
      # @return [Hash] Inactive contacts
      def inactive_contacts(id, days: 90)
        @client.get("/api/audiences/#{id}/inactive", params: { days: days })
      end
    end
  end
end
