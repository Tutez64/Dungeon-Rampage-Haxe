package settings.model;

class DamageNumbers {
	public static inline final NONE = "none";

	public static inline final MINE = "mine";

	public static inline final ALL = "all";

	public static inline final DEFAULT = "all";

	public function new() {}

	public static function coerce(raw:ASAny):String {
		var _loc2_ = ASCompat.toString(raw);
		if (_loc2_ == "none" || _loc2_ == "mine" || _loc2_ == "all") {
			return _loc2_;
		}
		return _loc2_ == "false" ? "none" : "all";
	}
}
