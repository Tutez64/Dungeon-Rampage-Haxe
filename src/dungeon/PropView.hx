package dungeon;

import facade.DBFacade;
import dr_floor.FloorView;
import starling.StarlingView;

class PropView extends FloorView {
	var mStarlingView:StarlingView;

	var mStarlingViewVisible:Bool = true;

	public function new(dbFacade:DBFacade, gameObject:Prop) {
		super(dbFacade, gameObject);
		mRoot.name = "PropView_" + gameObject.id;
		mRoot.mouseEnabled = false;
		mRoot.mouseChildren = false;
	}

	@:isVar public var starlingView(get, set):StarlingView;

	public function set_starlingView(value:StarlingView):StarlingView {
		mStarlingView = value;
		if (mStarlingView != null) {
			if (mStarlingViewVisible) {
				mStarlingView.addToStage();
			} else {
				mStarlingView.removeFromStage();
			}
		}
		return value;
	}

	function get_starlingView():StarlingView {
		return mStarlingView;
	}

	override public function addToStage() {
		super.addToStage();
		mStarlingViewVisible = true;
		if (mStarlingView != null) {
			mStarlingView.addToStage();
		}
	}

	override public function removeFromStage() {
		super.removeFromStage();
		mStarlingViewVisible = false;
		if (mStarlingView != null) {
			mStarlingView.removeFromStage();
		}
	}

	override public function destroy() {
		if (mStarlingView != null) {
			mStarlingView.dispose();
			mStarlingView = null;
		}
		super.destroy();
	}
}
