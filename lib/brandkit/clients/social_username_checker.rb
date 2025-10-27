# frozen_string_literal: true

require 'net/http'
require 'uri'
require 'colorize'

# Client module for interacting with external APIs.
#
# This module contains API client classes for various services.
# Each client handles platform-specific URL formatting and availability checking.
module Clients
  # Checks username availability across multiple social media platforms.
  #
  # This class provides functionality to verify if a username is available
  # on various social platforms by making HTTP requests to profile URLs
  # and analyzing the response codes and content.
  #
  # @example
  #   checker = SocialUsernameChecker.new
  #   available = checker.username_available?('myusername', :github)
  #
  class SocialUsernameChecker
    # Mapping of platform symbols to their profile URL templates.
    #
    # Each URL uses %<username>s format for string interpolation.
    # The platforms include major social networks like GitHub, Twitter,
    # Instagram, Facebook, YouTube, TikTok, Pinterest, LinkedIn, Reddit, and Threads.
    #
    # @return [Hash{Symbol => String}] Platform symbols to URL patterns
    PLATFORMS = {
      github: 'https://github.com/%<username>s',
      twitter: 'https://twitter.com/%<username>s',
      instagram: 'https://www.instagram.com/%<username>s',
      facebook: 'https://www.facebook.com/%<username>s',
      youtube: 'https://www.youtube.com/@%<username>s',
      tiktok: 'https://www.tiktok.com/@%<username>s',
      pinterest: 'https://www.pinterest.com/%<username>s',
      linkedin: 'https://www.linkedin.com/in/%<username>s',
      reddit: 'https://www.reddit.com/user/%<username>s',
      threads: 'https://www.threads.net/@%<username>s'
    }.freeze

    # Returns an array of supported platform names as strings.
    #
    # @return [Array<String>] Array of platform names like ["github", "twitter", ...]
    def supported_platforms
      PLATFORMS.keys.map(&:to_s)
    end

    # Check if a username is available on a given platform.
    #
    # Makes an HTTP request to the platform's profile URL and determines
    # availability based on HTTP status code and content analysis.
    #
    # @param username [String] Username to check for availability
    # @param platform [Symbol, String] Platform to check (e.g., :github or "github")
    # @return [Boolean] true if available, false if taken or on error
    #
    # @example
    #   checker.username_available?('myusername', :github)
    #   # => true or false
    def username_available?(username, platform)
      platform_key = platform.to_sym

      unless PLATFORMS.key?(platform_key)
        warn "Unsupported platform: #{platform}"
        return false
      end

      url = format(PLATFORMS[platform_key], username: username)
      uri = URI.parse(url)

      response = fetch_response(uri)

      # If HTTP status is not 200, assume username is available (profile not found)
      return true unless response.code == '200'

      # Check response body for username presence (basic heuristic)
      body = response.body.force_encoding('UTF-8')

      # If the username appears in the page content, it's likely taken
      !body.include?(username)
    rescue StandardError => e
      warn "⚠️ Error checking #{platform}: #{e.message}".colorize(:yellow)
      false
    end

    private

    # Perform a GET request and return the HTTP response object.
    #
    # Sends a synchronous HTTP GET request to the specified URI
    # and returns the response object for further analysis.
    #
    # @param uri [URI] The URI object to request
    # @return [Net::HTTPResponse] The HTTP response object
    def fetch_response(uri)
      Net::HTTP.get_response(uri)
    end

    # Remove TLD extension from a domain to get a clean username base.
    #
    # Extracts the main part of a domain name (before the first dot)
    # to use as a username for social media checks.
    #
    # @param domain [String] Domain name (e.g., "example.com")
    # @return [String] Username base (e.g., "example")
    #
    # @example
    #   strip_extension('example.com')
    #   # => 'example'
    def strip_extension(domain)
      domain.split('.').first
    end
  end
end
