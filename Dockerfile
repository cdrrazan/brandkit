
FROM ruby:4.0

WORKDIR /app

COPY . .

RUN gem install bundler && bundle install

CMD ["ruby", "app.rb"]
