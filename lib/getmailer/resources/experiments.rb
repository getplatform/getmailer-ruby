# frozen_string_literal: true

module Getmailer
  module Resources
    class Experiments
      def initialize(client)
        @client = client
      end

      # List all experiments
      #
      # @param status [String] Filter by status (draft, running, completed)
      # @return [Hash] List of experiments
      def list(status: nil)
        params = { status: status }.compact
        @client.get("/api/experiments", params: params)
      end

      # Create an A/B test experiment
      #
      # @param name [String] Experiment name
      # @param type [String] Test type (subject, from_name, content, send_time)
      # @param variants [Array<Hash>] Test variants
      # @param traffic_percentage [Integer] Percentage of traffic for test
      # @param winning_metric [String] Metric to determine winner
      # @param auto_select_winner [Boolean] Auto-select winner
      # @param duration_hours [Integer] Test duration
      # @return [Hash] Created experiment
      def create(
        name:,
        type:,
        variants:,
        traffic_percentage: 100,
        winning_metric: "open_rate",
        auto_select_winner: true,
        duration_hours: 24
      )
        @client.post("/api/experiments", body: {
          name: name,
          type: type,
          variants: variants,
          trafficPercentage: traffic_percentage,
          winningMetric: winning_metric,
          autoSelectWinner: auto_select_winner,
          durationHours: duration_hours
        })
      end

      # Get experiment by ID
      #
      # @param id [String] Experiment ID
      # @return [Hash] Experiment details
      def get(id)
        @client.get("/api/experiments/#{id}")
      end

      # Start an experiment
      #
      # @param id [String] Experiment ID
      # @return [Hash] Start result
      def start(id)
        @client.post("/api/experiments/#{id}/start")
      end

      # Stop an experiment
      #
      # @param id [String] Experiment ID
      # @return [Hash] Stop result
      def stop(id)
        @client.post("/api/experiments/#{id}/stop")
      end

      # Declare a winner
      #
      # @param id [String] Experiment ID
      # @param variant_id [String] Winning variant ID
      # @return [Hash] Result
      def declare_winner(id, variant_id:)
        @client.post("/api/experiments/#{id}/winner", body: {
          variantId: variant_id
        })
      end

      # Get experiment results
      #
      # @param id [String] Experiment ID
      # @return [Hash] Results with statistics
      def results(id)
        @client.get("/api/experiments/#{id}/results")
      end

      # Delete an experiment
      #
      # @param id [String] Experiment ID
      # @return [Hash] Deletion result
      def delete(id)
        @client.delete("/api/experiments/#{id}")
      end

      # Select variant for sending
      # Uses weighted random selection based on traffic allocation
      #
      # @param id [String] Experiment ID
      # @return [Hash] Selected variant
      def select_variant(id)
        @client.get("/api/experiments/#{id}/variant")
      end
    end
  end
end
