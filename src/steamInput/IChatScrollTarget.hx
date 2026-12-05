package steamInput;

interface IChatScrollTarget {
	@:isVar var canScroll(get, never):Bool;

	function scrollLines(lines:Int):Void;

	function refreshScrollGlyphs():Void;
}
