# Windows has no pkg-config; vcpkg's x64-windows import library is found on
# CRYSTAL_LIBRARY_PATH instead (see the README).
{% if flag?(:win32) %}
  @[Link("fribidi")]
{% else %}
  @[Link("fribidi", pkg_config: "fribidi")]
{% end %}
lib LibFriBidi
  fun get_bidi_types = fribidi_get_bidi_types(codepoints : UInt32*, length : Int32, types : UInt32*)
  fun get_bracket_types = fribidi_get_bracket_types(codepoints : UInt32*, length : Int32, types : UInt32*, brackets : UInt32*)
  fun embedding_levels = fribidi_get_par_embedding_levels_ex(types : UInt32*, brackets : UInt32*, length : Int32, base : UInt32*, levels : UInt8*) : UInt8
  fun reorder_line = fribidi_reorder_line(flags : UInt32, types : UInt32*, length : Int32, offset : Int32, base : UInt32, levels : UInt8*, visual : UInt32*, map : Int32*) : UInt8
end
