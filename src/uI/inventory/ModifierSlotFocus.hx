package uI.inventory;

import facade.DBFacade;
import uI.modifiers.UIModifier;
import flash.display.MovieClip;

/*internal*/
class ModifierSlotFocus extends CardFocusIcon {
	var mModifier:UIModifier;

	public function new(dbFacade:DBFacade, slot:MovieClip) {
		super(dbFacade, slot, true);
		this.enabled = false;
	}

	override function get_glows():Bool {
		return mModifier != null;
	}

	@:isVar public var modifier(never, set):UIModifier;

	public function set_modifier(value:UIModifier):UIModifier {
		if (mModifier != null) {
			mModifier.hideTooltip();
		}
		mModifier = value;
		this.enabled = value != null;
		if (mModifier != null && mIsFocused) {
			mModifier.showTooltip();
		}
		refreshGlow();
		return value;
	}

	override function onFocused() {
		super.onFocused();
		if (mModifier != null) {
			mModifier.showTooltip();
		}
	}

	override function onUnfocused() {
		super.onUnfocused();
		if (mModifier != null) {
			mModifier.hideTooltip();
		}
	}

	override public function destroy() {
		mModifier = null;
		super.destroy();
	}
}
