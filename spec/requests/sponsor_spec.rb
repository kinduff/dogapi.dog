# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Sponsor slot" do
  def slot(env = {})
    unset = %w[SPONSOR_NAME SPONSOR_URL SPONSOR_TEXT SPONSOR_IMAGE SPONSOR_IMAGE_PHONE]
    stub_const("ENV", ENV.to_h.except(*unset).merge(env))
    get "/terms"

    Nokogiri::HTML(response.body).at_css("aside.sponsor")
  end

  let(:text) { {"SPONSOR_NAME" => "Paws Up!", "SPONSOR_URL" => "https://playpawsup.com/", "SPONSOR_TEXT" => "Police dogs vs cat burglars"} }
  let(:banner) { text.merge("SPONSOR_IMAGE" => "/sponsors/paws-up.webp") }

  it "is for rent when nobody has it" do
    expect(slot.text).to include("Your ad here.")
  end

  it "shows a sponsor without a picture as text" do
    aside = slot(text)

    expect(aside.at_css(".sponsor-body a").text).to eq("Paws Up!")
    expect(aside.text).to include("Police dogs vs cat burglars")
    expect(aside.at_css("img")).to be_nil
  end

  it "shows a banner that links to the sponsor and says what it is" do
    aside = slot(banner)
    link = aside.at_css("> a")

    expect(aside.text).to include("Sponsored")
    expect(link["href"]).to eq("https://playpawsup.com/")
    expect(link["rel"]).to eq("noopener sponsored")
    expect(link.at_css("img")["src"]).to eq("/sponsors/paws-up.webp")
    expect(link.at_css("img")["alt"]).to eq("Paws Up! Police dogs vs cat burglars")
    expect(link.at_css("source")).to be_nil
  end

  it "links the sponsored label to the ads email" do
    [text, banner].each do |env|
      label = slot(env).at_css(".sponsor-label a")

      expect(label.text).to eq("Sponsored")
      expect(label["href"]).to eq("mailto:dev@dogapi.dog?subject=Advertising%20on%20Dog%20API")
    end
  end

  it "gives phones their own picture when there is one" do
    source = slot(banner.merge("SPONSOR_IMAGE_PHONE" => "/sponsors/paws-up-phone.webp")).at_css("picture source")

    expect(source["srcset"]).to eq("/sponsors/paws-up-phone.webp")
    expect(source["media"]).to eq("(max-width: 600px)")
  end
end
