# frozen_string_literal: true

module Getmailer
  module Resources
    class Monitoring
      def initialize(client)
        @client = client
      end

      # Get system health status
      #
      # @return [Hash] Health check results
      def health
        @client.get("/api/monitoring")
      end

      # Get system metrics
      #
      # @return [Hash] Current metrics
      def metrics
        @client.get("/api/monitoring/metrics")
      end

      # Get email statistics
      #
      # @param days [Integer] Number of days
      # @return [Hash] Email statistics
      def stats(days: 7)
        @client.get("/api/stats", params: { days: days })
      end

      # Get reputation score
      #
      # @return [Hash] Reputation metrics
      def reputation
        @client.get("/api/reputation")
      end

      # Get predictive reputation
      #
      # @return [Hash] Predicted reputation trends
      def predictive_reputation
        @client.get("/api/reputation/predictive")
      end

      # Get analytics
      #
      # @param start_date [Date, String] Start date
      # @param end_date [Date, String] End date
      # @return [Hash] Analytics data
      def analytics(start_date: nil, end_date: nil)
        params = {}
        params[:startDate] = format_date(start_date) if start_date
        params[:endDate] = format_date(end_date) if end_date

        @client.get("/api/analytics", params: params.compact)
      end

      # Compare analytics between periods
      #
      # @param period1_start [Date, String] First period start
      # @param period1_end [Date, String] First period end
      # @param period2_start [Date, String] Second period start
      # @param period2_end [Date, String] Second period end
      # @return [Hash] Comparison data
      def compare(period1_start:, period1_end:, period2_start:, period2_end:)
        @client.get("/api/analytics/compare", params: {
          period1Start: format_date(period1_start),
          period1End: format_date(period1_end),
          period2Start: format_date(period2_start),
          period2End: format_date(period2_end)
        })
      end

      private

      def format_date(date)
        return date if date.is_a?(String)
        return date.iso8601 if date.respond_to?(:iso8601)

        date.to_s
      end
    end
  end
end
