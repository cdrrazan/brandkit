# frozen_string_literal: true

require 'byebug'
require 'tty-prompt'
require 'tty-table'
require 'colorize'
require 'artii'
require 'dotenv/load' # loads .env into ENV before NamecheapClient reads it

require_relative 'domain_checker'
require_relative 'social_username_checker'
require_relative 'namecheap_client'

# Namespace for BrandKit's CLI and its API clients.
module Clients
  # Main CLI class for BrandKit application.
  #
  # Handles user interaction through TTY::Prompt, displays branded banners,
  # and orchestrates the flow of domain checking and social media username checking.
  #
  # @example
  #   app = Clients::BrandKit.new
  #   app.run
  class BrandKit
    # Set up the prompt and ASCII art generator.
    #
    # Also records whether +--json+ was passed. The flag is parsed but not used
    # by any output path yet.
    #
    # @return [BrandKit]
    def initialize
      @prompt = TTY::Prompt.new
      @artii = Artii::Base.new
      @json_output = ARGV.include?('--json')
    end

    # Run the full interactive flow.
    #
    # 1. Show the intro banner
    # 2. Take the domain from +--domain=+ or prompt for it
    # 3. Check domain availability
    # 4. Show the result, with a purchase link when an exact domain is available
    # 5. Optionally check social username availability
    # 6. Show the farewell banner
    #
    # @return [void]
    def run
      intro_banner

      domain = extract_domain_from_argv || prompt_for_domain
      domain_result = DomainChecker.new(domain).check

      show_result_box(domain_result[:message])

      print_purchase_link(domain_result) if domain_result[:link]

      ask_social_check(domain_result[:domain])
      farewell_banner
    end

    private

    # Read the domain from a +--domain=example.com+ argument.
    #
    # @return [String, nil] the domain, or nil when the flag isn't given
    def extract_domain_from_argv
      domain_arg = ARGV.find { |arg| arg.start_with?('--domain=') }
      domain_arg&.split('=', 2)&.last
    end

    # Ask the user for a domain or base name.
    #
    # @return [String, nil] what the user typed
    def prompt_for_domain
      colored_prompt('🌐 Enter domain (e.g. example or example.com):')
    end

    # Print the ASCII art intro banner with the app title and tagline.
    #
    # @return [void]
    def intro_banner
      ascii = @artii.asciify('BrandKit').colorize(:cyan)
      puts ascii

      width = 60
      title = '🚀 Welcome to BrandKit'
      top_border = " #{title.ljust(width - 2)}"
      bottom_border = '─' * width

      body = [
        '',
        'The fastest way to check domain and',
        'social media username availability!',
        ''
      ].map { |line| line.colorize(:light_white).center(width) }

      puts top_border
      body.each { |line| puts line }
      puts bottom_border
    end

    # Print the farewell banner.
    #
    # @return [void]
    def farewell_banner
      width = 60
      title = '👋'
      top_border = " #{title.ljust(width - 2)}"
      bottom_border = '─' * width

      body = [
        '',
        'Thanks for using BrandKit!',
        'Start building your brand today. ✨',
        ''
      ].map { |line| line.colorize(:light_magenta).center(width) }

      puts top_border
      body.each { |line| puts line }
      puts bottom_border
    end

    # Print a bordered status box around a message. Does nothing for a blank message.
    #
    # @param message [String] message to display (may already be colorized)
    # @param color [Symbol] colorize color for the borders
    # @return [void]
    def show_result_box(message, color = :light_white)
      return if message.to_s.strip.empty?

      width = 60
      label = '✦ Domain Status'
      top_border = " #{label.ljust(width - 2)}"
      bottom_border = '─' * width

      body = ['', message.center(width), '']

      puts "\n"
      puts top_border.colorize(color)
      body.each { |line| puts line }
      puts bottom_border.colorize(color)
    end

    # Ask a question with a colorized label.
    #
    # @param question [String] question to ask
    # @return [String, nil] the user's answer
    def colored_prompt(question)
      @prompt.ask(question.colorize(:light_blue))
    end

    # Print the Namecheap registration link for a domain.
    #
    # @param domain_result [Hash] result from {DomainChecker#check}; uses its +:domain+ key
    # @return [void]
    def print_purchase_link(domain_result)
      purchase_url = "https://www.namecheap.com/domains/registration/results/?domain=#{domain_result[:domain]}"
      puts "\n🔗 #{'Purchase here:'.colorize(:light_green)} #{purchase_url.underline}"
      puts "\n"
    end

    # Offer a social username check, let the user pick platforms, and print the results table.
    #
    # The username is the domain without its extension (+example.com+ → +example+).
    #
    # @param domain [String] domain or base name the username is derived from
    # @return [void]
    def ask_social_check(domain)
      return unless @prompt.yes?('📱 Check if the username is available on social platforms?'.colorize(:light_cyan))

      all_choice = '🌍 All supported platforms'
      choices = [all_choice] + SocialUsernameChecker::PLATFORMS.keys.map(&:to_s)

      selected = prompt_platform_selection(choices, all_choice)

      platforms_to_check = if selected.include?(all_choice)
                              SocialUsernameChecker::PLATFORMS.keys
                            else
                              selected.map(&:to_sym)
                            end

      checker = SocialUsernameChecker.new
      # strip_extension is private on the checker; send reuses it rather than duplicating the logic.
      username = checker.send(:strip_extension, domain)

      results = platforms_to_check.map do |platform|
        available = checker.username_available?(username, platform)
        status = available ? '✔ Available'.colorize(:green) : '✘ Taken'.colorize(:red)
        [platform.to_s.capitalize, status]
      end

      table = TTY::Table.new(['📡 Platform', '🔍 Status'], results)
      puts "\n#{table.render(:unicode, padding: [0, 3], alignment: [:center])}"
    end

    # Prompt until the user picks at least one platform, and not "all" together with specific ones.
    #
    # @param choices [Array<String>] the "all" choice followed by platform names
    # @param all_choice [String] label of the "all supported platforms" choice
    # @return [Array<String>] the selected choices
    def prompt_platform_selection(choices, all_choice)
      selected = []

      loop do
        puts "\n"
        selected = @prompt.multi_select('✔ Select platforms to check (space to select):'.colorize(:cyan), choices, per_page: 12)

        if selected.empty?
          puts '⚠️  You must select at least one platform.'.colorize(:yellow)
        elsif selected.include?(all_choice) && selected.length > 1
          puts "⚠️  Please select either '#{all_choice}' or specific platforms, not both.".colorize(:yellow)
        else
          break
        end
      end

      selected
    end
  end
end
