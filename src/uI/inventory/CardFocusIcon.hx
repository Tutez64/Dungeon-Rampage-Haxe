package uI.inventory;

import brain.uI.UIObject;
import dBGlobals.DBGlobal;
import facade.DBFacade;
import flash.display.MovieClip;
import flash.events.MouseEvent;
import flash.filters.GlowFilter;

/*internal*/
class CardFocusIcon extends UIObject {
	var mGlow:GlowFilter;

	public function new(dbFacade:DBFacade, root:MovieClip, dontKillChildren:Bool = false, glow:GlowFilter = null) {
		super(dbFacade, root, 0, dontKillChildren);
		mGlow = glow ?? DBGlobal.UI_ROLLOVER_FILTER;
	}

	@:isVar var glows(get, never):Bool;

	function get_glows():Bool {
		return mTooltip != null && mTooltip.visible;
	}

	public function refreshGlow() {
		if (mRoot != null) {
			setGlow(mHighlightApplied && glows);
		}
	}

	override function onRollOver(event:MouseEvent) {
		super.onRollOver(event);
		setGlow(glows);
	}

	override function onRollOut(event:MouseEvent) {
		super.onRollOut(event);
		setGlow(false);
	}

	function setGlow(on:Bool) {
		var _loc3_:GlowFilter = null;
		var _loc4_:Array<ASAny> = [];
		var _loc2_:ASObject;
		final __ax4_iter_367 = mRoot.filters;
		if (checkNullIteratee(__ax4_iter_367))
			for (_tmp_ in __ax4_iter_367) {
				_loc2_ = _tmp_;
				_loc3_ = ASCompat.dynamicAs(_loc2_, GlowFilter);
				if (!(_loc3_ != null && _loc3_.color == mGlow.color && _loc3_.blurX == mGlow.blurX && _loc3_.strength == mGlow.strength)) {
					_loc4_.push(_loc2_);
				}
			}
		if (on) {
			_loc4_.push(mGlow);
		}
		mRoot.filters = cast(_loc4_);
	}
}
