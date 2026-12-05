package town;

import brain.facade.Facade;
import brain.uI.UIButton;
import dBGlobals.DBGlobal;
import flash.display.DisplayObject;
import flash.display.MovieClip;
import flash.events.MouseEvent;
import flash.geom.Point;
import flash.geom.Rectangle;

class TownBuildingButton extends UIButton {
	static inline final HIGHLIGHT_SCALE:Float = 1.1;

	var mRestX:Float = Math.NaN;

	var mRestY:Float = Math.NaN;

	var mRestScaleX:Float = Math.NaN;

	var mRestScaleY:Float = Math.NaN;

	var mCentre:Point;

	public function new(facade:Facade, root:MovieClip) {
		super(facade, root);
		rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		mRoot.mouseChildren = false;
		mRestX = mRoot.x;
		mRestY = mRoot.y;
		mRestScaleX = mRoot.scaleX;
		mRestScaleY = mRoot.scaleY;
	}

	override function onRollOver(event:MouseEvent) {
		super.onRollOver(event);
		scaleTo(1.1);
	}

	override function onRollOut(event:MouseEvent) {
		super.onRollOut(event);
		scaleTo(1);
	}

	function scaleTo(factor:Float) {
		var _loc2_:Rectangle = null;
		if (mRoot == null) {
			return;
		}
		if (mCentre == null) {
			_loc2_ = visibleBounds();
			mCentre = new Point(_loc2_.x + _loc2_.width / 2, _loc2_.y + _loc2_.height / 2);
		}
		mRoot.scaleX = mRestScaleX * factor;
		mRoot.scaleY = mRestScaleY * factor;
		mRoot.x = mRestX + mRestScaleX * mCentre.x * (1 - factor);
		mRoot.y = mRestY + mRestScaleY * mCentre.y * (1 - factor);
	}

	function visibleBounds():Rectangle {
		var _loc2_ = 0;
		var _loc3_:DisplayObject = null;
		var _loc1_ = new Rectangle();
		_loc2_ = 0;
		while (_loc2_ < mRoot.numChildren) {
			_loc3_ = mRoot.getChildAt(_loc2_);
			if (_loc3_.visible) {
				_loc1_ = _loc1_.union(_loc3_.getBounds(mRoot));
			}
			_loc2_++;
		}
		return _loc1_;
	}
}
