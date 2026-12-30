# frozen_string_literal: true
require "rails_helper"

RSpec.describe Editor::Markdown do
  it "round-trips common Markdown through the editor's HTML" do
    markdown = <<~MARKDOWN.strip
      ## A heading

      Some **bold**, _italic_, `code`, and a [link](https://example.com).
      A line break.

      - one
      - two
        - nested

      1. first
      2. second

      > A quote

      ```ruby
      def hello
        "world"
      end
      ```
    MARKDOWN

    html = described_class.to_html(markdown)
    expect(html).to include('<pre data-language="ruby">')
    expect(described_class.to_markdown(html)).to eq markdown
  end

  it "preserves literal quotes, dashes, and ellipses" do
    markdown = %(It's "quoted" -- and --- so on...)
    expect(described_class.to_markdown(described_class.to_html(markdown))).to eq markdown
  end

  it "converts Lexxy's HTML to Markdown" do
    html = <<~HTML
      <p><b><strong>Bold</strong></b>, <i><em>italic</em></i> and <s>struck</s>.<br>Next line</p>
      <pre data-language="js" data-highlight-language="js">const a = 1;<br>const b = 2;</pre>
      <ul><li>item</li></ul>
    HTML

    expect(described_class.to_markdown(html)).to eq <<~MARKDOWN.strip
      **Bold**, _italic_ and ~~struck~~.
      Next line

      ```js
      const a = 1;
      const b = 2;
      ```

      - item
    MARKDOWN
  end

  it "keeps the original Markdown of unchanged blocks" do
    original = "Some *emphasis*.\n\nChange me.\n\n```\na\n\nb\n```"
    html = described_class.to_html(original).sub("Change me.", "Changed <em>this</em>.")

    expect(described_class.to_markdown(html, original: original)).to eq "Some *emphasis*.\n\nChanged *this*.\n\n```\na\n\nb\n```"
  end

  it "straightens quotes in changed blocks, leaving unchanged ones alone" do
    original = "It’s unchanged.\n\nIt’s “changing.”"
    html = described_class.to_html(original).sub("changing", "changed")

    expect(described_class.to_markdown(html, original: original)).to eq %(It’s unchanged.\n\nIt's "changed.")
  end

  it "keeps literal punctuation literal when a paragraph is edited" do
    original = 'A literal \\*star\\*, a \\[fake\\](link), `code`, and snake_case.'
    html = described_class.to_html(original).sub("literal", "changed")

    expect(described_class.to_markdown(html, original: original)).to eq 'A changed \\*star\\*, a \\[fake](link), `code`, and snake_case.'
    expect(described_class.to_html(described_class.to_markdown(html))).to include("*star*", "[fake](link)")
  end

  it "keeps literal entities and tildes literal when a paragraph is edited" do
    original = "A literal &amp;copy; and \\~\\~not struck\\~\\~ and ~5 minutes."
    html = described_class.to_html(original).sub("literal", "changed")

    markdown = described_class.to_markdown(html)
    expect(described_class.to_html(markdown)).to include("&amp;copy;", "~~not struck~~", "~5 minutes")
    expect(markdown).to include("~5 minutes")
  end

  describe "spaces that Lexxy writes as non-breaking spaces" do
    it "keeps the original Markdown when they start a line" do
      original = "Some text.\n  ![Alt](/image.jpg)\n  More text."
      html = %(<p>Some text.<br>&nbsp;<action-text-attachment content-type="text/html" content='<img src="/image.jpg" alt="Alt">'></action-text-attachment><br>&nbsp;More text.</p>)

      expect(described_class.to_markdown(html, original: original)).to eq original
    end

    it "turns them back into plain spaces" do
      expect(described_class.to_markdown("<p>&nbsp;One &nbsp;two.<br><em>&nbsp;Three</em></p>")).to eq "One two.\n _Three_"
    end

    it "keeps non-breaking spaces the author wrote" do
      expect(described_class.to_markdown("<p>10&nbsp;km&nbsp;&nbsp;away</p>")).to eq "10\u00a0km\u00a0\u00a0away"
    end
  end

  describe "neighboring links to the same address, which Lexxy joins" do
    let(:original) { "See [Philanthropy, in](https://example.com)_[The Good Society](https://example.com)_ today." }
    let(:html) { '<p>See <a href="https://example.com">Philanthropy, in<em>The Good Society</em></a> today.</p>' }

    it "keeps the original Markdown when unchanged" do
      expect(described_class.to_markdown(html, original: original)).to eq original
    end

    it "keeps the link and emphasis when the paragraph is edited" do
      markdown = described_class.to_markdown(html.sub("today", "now"), original: original)

      expect(markdown).to eq "See [Philanthropy, in*The Good Society*](https://example.com) now."
      expect(described_class.to_html(markdown)).to include "in<em>The Good Society</em></a>"
    end

    it "keeps links to different addresses separate" do
      markdown = "[a](https://example.com/a)[b](https://example.com/b)"
      expect(described_class.to_markdown(described_class.to_html(markdown))).to eq markdown
    end
  end

  it "uses asterisks for italics that touch a word" do
    expect(described_class.to_markdown("<p>un<em>frigging</em>believable <em>really </em>so</p>")).to eq "un*frigging*believable _really_ so"
  end

  it "escapes text that would start a heading or list" do
    expect(described_class.to_markdown("<p># not a heading</p><p>1. not a list</p>")).to eq "\\# not a heading\n\n1\\. not a list"
  end

  it "extracts the displayed text" do
    expect(described_class.to_text("<p>One <b>two</b></p><p>Three</p>")).to eq "One two\n\nThree"
  end
end
