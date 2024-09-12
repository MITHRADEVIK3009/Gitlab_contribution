# frozen_string_literal: true

require "spec_helper"

RSpec.describe Pajamas::AccordionItemComponent, type: :component, feature_category: :shared do
  let(:title) { "This is a title" }
  let(:content) { "This is the content" }
  let(:state) { :opened }
  let(:variant) { :default }
  let(:category) { :default }
  let(:header_class) { "header-class" }

  before do
    render_inline(described_class.new(title: title, state: state, header_class: header_class)) do |_c|
      content
    end
  end

  describe "title param" do
    it "is shown inside the accordion" do
      expect(page).to have_button(title)
    end
  end

  describe "content" do
    it "is shown inside the accordion" do
      expect(page).to have_css ".accordion-item", text: content
    end
  end

  describe "state (opened) param" do
    it "renders the show class" do
      expect(page).to have_selector('.show')
    end

    it "renders a chevron-down icon" do
      expect(page).to have_selector('[data-testid="chevron-down-icon"]')
    end

    it "renders a button with the correct aria-expanded value" do
      expect(page).to have_selector('button[aria-expanded="true"]')
    end
  end

  describe "state (closed) param" do
    before do
      render_inline(described_class.new(title: title, state: :closed))
    end

    it "does not render the show class" do
      expect(page).not_to have_selector('.show')
    end

    it "renders a chevron-right icon" do
      expect(page).to have_selector('[data-testid="chevron-right-icon"]')
    end

    it "renders a button with the correct aria-expanded value" do
      expect(page).to have_selector('button[aria-expanded="false"]')
    end
  end

  describe "header_class param" do
    it "renders the header class" do
      expect(page).to have_css "span.#{header_class}", text: title
    end
  end

  describe "variant (link) param" do
    it "renders the link variant" do
      expect(page).to have_css '.gl-button.btn.btn-md.btn-link', text: title
    end
  end

  describe "variant (default) param" do
    before do
      render_inline(described_class.new(title: title, state: state, variant: variant))
    end

    it "renders the default variant" do
      expect(page).to have_css '.gl-button.btn.btn-md.btn-default', text: title
    end
  end

  describe "category (default) param" do
    before do
      render_inline(described_class.new(title: title, state: state, variant: variant, category: category))
    end

    it "renders the default variant" do
      expect(page).to have_css '.gl-button.btn.btn-md.btn-default.btn-default-', text: title
    end
  end

  describe "category (tertiary) param" do
    before do
      render_inline(described_class.new(title: title, state: state, variant: variant, category: :tertiary))
    end

    it "renders the tertiary variant" do
      expect(page).to have_css '.gl-button.btn.btn-md.btn-default.btn-default-tertiary', text: title
    end
  end
end
