# frozen_string_literal: true

module Getmailer
  class Client
    DEFAULT_BASE_URL = "https://api.getmailer.dev"
    DEFAULT_TIMEOUT = 30

    attr_reader :api_key, :base_url, :timeout

    def initialize(api_key:, base_url: nil, timeout: nil)
      @api_key = api_key || ENV["GETMAILER_API_KEY"]
      @base_url = base_url || ENV["GETMAILER_BASE_URL"] || DEFAULT_BASE_URL
      @timeout = timeout || DEFAULT_TIMEOUT

      raise AuthenticationError, "API key is required" unless @api_key
    end

    def emails
      @emails ||= Resources::Emails.new(self)
    end

    def domains
      @domains ||= Resources::Domains.new(self)
    end

    def templates
      @templates ||= Resources::Templates.new(self)
    end

    def webhooks
      @webhooks ||= Resources::Webhooks.new(self)
    end

    def audiences
      @audiences ||= Resources::Audiences.new(self)
    end

    def suppression
      @suppression ||= Resources::Suppression.new(self)
    end

    def experiments
      @experiments ||= Resources::Experiments.new(self)
    end

    def validation
      @validation ||= Resources::Validation.new(self)
    end

    def monitoring
      @monitoring ||= Resources::Monitoring.new(self)
    end

    def request(method, path, body: nil, params: nil)
      response = connection.send(method, path) do |req|
        req.params = params if params
        req.body = body.to_json if body
      end

      handle_response(response)
    rescue Faraday::TimeoutError
      raise NetworkError, "Request timed out"
    rescue Faraday::ConnectionFailed => e
      raise NetworkError, "Connection failed: #{e.message}"
    end

    def get(path, params: nil)
      request(:get, path, params: params)
    end

    def post(path, body: nil)
      request(:post, path, body: body)
    end

    def put(path, body: nil)
      request(:put, path, body: body)
    end

    def patch(path, body: nil)
      request(:patch, path, body: body)
    end

    def delete(path)
      request(:delete, path)
    end

    private

    def connection
      @connection ||= Faraday.new(url: base_url) do |f|
        f.headers["Authorization"] = "Bearer #{api_key}"
        f.headers["Content-Type"] = "application/json"
        f.headers["User-Agent"] = "getmailer-ruby/#{VERSION}"

        f.request :retry, {
          max: 3,
          interval: 0.5,
          interval_randomness: 0.5,
          backoff_factor: 2,
          retry_statuses: [429, 500, 502, 503, 504],
          retry_if: ->(env, _exc) { env.status == 429 }
        }

        f.options.timeout = timeout
        f.options.open_timeout = 10

        f.adapter Faraday.default_adapter
      end
    end

    def handle_response(response)
      body = parse_response(response)

      case response.status
      when 200..299
        body
      when 401
        raise AuthenticationError.new(
          body["error"] || "Authentication failed",
          status_code: response.status,
          response_body: body
        )
      when 400, 422
        raise ValidationError.new(
          body["error"] || "Validation failed",
          status_code: response.status,
          response_body: body
        )
      when 404
        raise NotFoundError.new(
          body["error"] || "Resource not found",
          status_code: response.status,
          response_body: body
        )
      when 429
        raise RateLimitError.new(
          body["error"] || "Rate limit exceeded",
          status_code: response.status,
          response_body: body,
          retry_after: response.headers["Retry-After"]&.to_i
        )
      when 500..599
        raise ServerError.new(
          body["error"] || "Server error",
          status_code: response.status,
          response_body: body
        )
      else
        raise Error.new(
          body["error"] || "Unknown error",
          status_code: response.status,
          response_body: body
        )
      end
    end

    def parse_response(response)
      return {} if response.body.nil? || response.body.empty?

      JSON.parse(response.body)
    rescue JSON::ParserError
      { "error" => "Invalid JSON response" }
    end
  end
end
