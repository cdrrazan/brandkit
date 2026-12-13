# frozen_string_literal: true

require 'httparty'

# Namespace for BrandKit's CLI and its API clients.
module Clients
  # A client for interacting with the Namecheap XML API.
  #
  # This class provides methods to check domain availability using
  # Namecheap's API. It handles authentication, request building,
  # and response parsing.
  #
  # @example
  #   client = NamecheapClient.new
  #   results = client.check_domains(['example.com', 'test.net'])
  #
  class NamecheapClient
    include HTTParty
    base_uri 'https://api.namecheap.com/xml.response'

    # Read-only access to API credentials and user info.
    #
    # @return [String] API user from environment
    # @return [String] API key from environment
    # @return [String] Username from environment
    # @return [String] Client IP from environment
    attr_reader :api_user, :api_key, :username, :client_ip

    # Initialize a new Namecheap client with credentials from environment.
    #
    # Reads the following environment variables:
    # - NAMECHEAP_API_USER: API user identifier
    # - NAMECHEAP_API_KEY: API authentication key
    # - NAMECHEAP_USERNAME: Namecheap account username
    # - CLIENT_IP: IP address for API validation
    #
    # @raise [KeyError] if any required environment variable is missing
    def initialize
      @api_user = ENV.fetch('NAMECHEAP_API_USER')
      @api_key = ENV.fetch('NAMECHEAP_API_KEY')
      @username = ENV.fetch('NAMECHEAP_USERNAME')
      @client_ip = ENV.fetch('CLIENT_IP')
    end

    # Check availability for multiple domains.
    #
    # Sends a bulk domain availability check to Namecheap API
    # and returns the results for all requested domains.
    #
    # Errors are not raised: they're printed to stderr and +false+ is returned.
    #
    # @param domains [Array<String>] Array of domain names to check
    # @return [Array<Hash>, Hash, nil, false] the parsed +DomainCheckResult+: an Array of
    #   Hashes for several domains, a single Hash for one domain (each with "Domain" and
    #   "Available" as "true"/"false" strings), nil if the response has no result, or
    #   +false+ when the request fails
    #
    # @example
    #   results = client.check_domains(['example.com', 'test.net'])
    def check_domains(domains)
      response = make_request(
        command: 'namecheap.domains.check',
        params: { DomainList: domains.join(',') }
      )

      response.dig('ApiResponse', 'CommandResponse', 'DomainCheckResult')
    rescue StandardError => e
      warn "Error checking domains: #{e.message}"
      false
    end

    private

    # Build query parameters for the Namecheap API request.
    #
    # Merges authentication parameters with command-specific parameters
    # to create the complete query hash for the API call.
    #
    # @param command [String] The Namecheap API command to execute
    # @param params [Hash] Additional command-specific parameters
    # @return [Hash] Complete query parameters including auth info
    def build_query(command:, params: {})
      {
        ApiUser: api_user,
        ApiKey: api_key,
        UserName: username,
        ClientIp: client_ip,
        Command: command
      }.merge(params)
    end

    # Perform HTTP GET request to Namecheap API.
    #
    # Builds the request query, sends the GET request, and validates
    # both HTTP status and response structure.
    #
    # @param command [String] The API command to call
    # @param params [Hash] Command-specific parameters
    # @return [Hash] Parsed XML response as a Hash
    # @raise [StandardError] if HTTP request fails or response is invalid
    def make_request(command:, params: {})
      query = build_query(command: command, params: params)
      response = self.class.get('/', query: query)

      raise "API call failed with HTTP #{response.code}" unless response.success?

      parsed = response.parsed_response
      raise 'Invalid API response structure' unless parsed.is_a?(Hash)

      parsed
    end
  end
end
