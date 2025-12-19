# frozen_string_literal: true

require "faraday"
require "faraday/retry"
require "json"

require_relative "getmailer/version"
require_relative "getmailer/errors"
require_relative "getmailer/client"
require_relative "getmailer/resources/emails"
require_relative "getmailer/resources/domains"
require_relative "getmailer/resources/templates"
require_relative "getmailer/resources/webhooks"
require_relative "getmailer/resources/audiences"
require_relative "getmailer/resources/suppression"
require_relative "getmailer/resources/experiments"
require_relative "getmailer/resources/validation"
require_relative "getmailer/resources/monitoring"

module Getmailer
  class << self
    attr_accessor :api_key, :base_url

    def configure
      yield self
    end

    def client
      @client ||= Client.new(api_key: api_key, base_url: base_url)
    end

    # Convenience methods
    def send_email(**args)
      client.emails.send(**args)
    end

    def send_batch(emails)
      client.emails.send_batch(emails)
    end
  end
end
