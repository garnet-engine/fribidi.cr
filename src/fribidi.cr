require "./lib_fri_bidi"

module FriBidi
  class Error < Exception
  end

  enum BaseDirection : UInt32
    Auto =  64
    LTR  = 272
    RTL  = 273
  end

  class Paragraph
    getter text : String
    getter base_direction : BaseDirection
    @types : Array(UInt32)
    @levels : Array(UInt8)
    @byte_offsets : Array(Int32)

    def initialize(@text, requested : BaseDirection = BaseDirection::Auto)
      raise ArgumentError.new("Bidi input must be valid UTF-8 within 65536 bytes") unless text.valid_encoding? && text.bytesize <= 65_536
      codepoints = [] of UInt32
      @byte_offsets = [] of Int32
      byte = 0
      text.each_char do |char|
        codepoints << char.ord.to_u32
        @byte_offsets << byte
        byte += char.bytesize
      end
      @byte_offsets << text.bytesize
      @types = Array(UInt32).new(codepoints.size, 0_u32)
      brackets = Array(UInt32).new(codepoints.size, 0_u32)
      @levels = Array(UInt8).new(codepoints.size, 0_u8)
      base = requested.value
      unless codepoints.empty?
        LibFriBidi.get_bidi_types(codepoints, codepoints.size, @types)
        LibFriBidi.get_bracket_types(codepoints, codepoints.size, @types, brackets)
        raise Error.new("Bidi resolution failed") if LibFriBidi.embedding_levels(@types, brackets, codepoints.size, pointerof(base), @levels) == 0
      end
      @base_direction = base == BaseDirection::RTL.value ? BaseDirection::RTL : BaseDirection::LTR
    end

    def size : Int32
      @levels.size
    end

    def level(index : Int32) : UInt8
      @levels[index]
    end

    # Maps a logical character *index* to its UTF-8 byte offset.
    # An index equal to `#size` returns the end of the paragraph.
    def byte_offset(index : Int32) : Int32
      @byte_offsets[index]
    end

    # Logical character indices in final left-to-right display order.
    def visual_indices(first : Int32 = 0, count : Int32 = size - first) : Array(Int32)
      raise IndexError.new unless 0 <= first <= size && 0 <= count <= size - first
      return [] of Int32 if count == 0
      levels = @levels.dup
      map = Array(Int32).new(size) { |i| i }
      result = LibFriBidi.reorder_line(262_147_u32, @types, count, first, base_direction.value, levels, Pointer(UInt32).null, map)
      raise Error.new("Bidi line reordering failed") if result == 0
      map[first, count]
    end
  end
end
