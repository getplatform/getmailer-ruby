# frozen_string_literal: true

module Getmailer
  module Resources
    class Templates
      def initialize(client)
        @client = client
      end

      # List all templates
      #
      # @return [Hash] List of templates
      def list
        @client.get("/api/templates")
      end

      # Create a template
      #
      # @param name [String] Template name
      # @param subject [String] Email subject (supports variables)
      # @param html [String] HTML content
      # @param text [String] Plain text content
      # @return [Hash] Created template
      def create(name:, subject:, html: nil, text: nil)
        @client.post("/api/templates", body: {
          name: name,
          subject: subject,
          html: html,
          text: text
        }.compact)
      end

      # Get template by ID
      #
      # @param id [String] Template ID
      # @return [Hash] Template details
      def get(id)
        @client.get("/api/templates/#{id}")
      end

      # Update a template
      #
      # @param id [String] Template ID
      # @param name [String] Template name
      # @param subject [String] Email subject
      # @param html [String] HTML content
      # @param text [String] Plain text content
      # @return [Hash] Updated template
      def update(id, **attributes)
        @client.patch("/api/templates/#{id}", body: attributes)
      end

      # Delete a template
      #
      # @param id [String] Template ID
      # @return [Hash] Deletion result
      def delete(id)
        @client.delete("/api/templates/#{id}")
      end

      # Render a template with variables
      #
      # @param id [String] Template ID
      # @param variables [Hash] Template variables
      # @return [Hash] Rendered HTML and text
      def render(id, variables: {})
        @client.post("/api/templates/render", body: {
          templateId: id,
          variables: variables
        })
      end

      # Preview a template
      #
      # @param id [String] Template ID
      # @param variables [Hash] Preview variables
      # @return [Hash] Preview HTML
      def preview(id, variables: {})
        @client.post("/api/templates/#{id}/preview", body: {
          variables: variables
        })
      end

      # Get template versions
      #
      # @param id [String] Template ID
      # @return [Hash] List of versions
      def versions(id)
        @client.get("/api/templates/#{id}/versions")
      end

      # Rollback to a previous version
      #
      # @param id [String] Template ID
      # @param version_id [String] Version ID
      # @return [Hash] Rollback result
      def rollback(id, version_id:)
        @client.post("/api/templates/#{id}/rollback", body: {
          versionId: version_id
        })
      end
    end
  end
end
