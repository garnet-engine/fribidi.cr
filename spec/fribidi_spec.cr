require "spec"
require "../src/fribidi"

it "resolves paragraph levels and returns line-local visual ordering" do
  paragraph = FriBidi::Paragraph.new("abc אבג")
  paragraph.base_direction.ltr?.should be_true
  paragraph.visual_indices.should eq([0, 1, 2, 3, 6, 5, 4])
  paragraph.visual_indices(4, 3).should eq([6, 5, 4])
  paragraph.level(4).odd?.should be_true
  paragraph.byte_offset(4).should eq(4)
  paragraph.byte_offset(7).should eq(10)
end

it "supports explicit and automatic RTL paragraphs with copied analysis" do
  paragraph = FriBidi::Paragraph.new("אבג 12")
  paragraph.base_direction.rtl?.should be_true
  paragraph.visual_indices.sort.should eq((0...6).to_a)
  FriBidi::Paragraph.new("123", :rtl).base_direction.rtl?.should be_true
  expect_raises(ArgumentError) { FriBidi::Paragraph.new("a" * 65_537) }
  expect_raises(IndexError) { paragraph.visual_indices(-1, 2) }
end
