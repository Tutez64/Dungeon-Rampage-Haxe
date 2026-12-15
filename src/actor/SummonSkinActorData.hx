package actor;

import facade.DBFacade;
import gameMasterDictionary.GMSkinVisualOverride;

class SummonSkinActorData extends ActorData {
	var mVisualOverride:GMSkinVisualOverride;

	public function new(facade:DBFacade, actorGameObject:ActorGameObject, visualOverride:GMSkinVisualOverride) {
		super(facade, actorGameObject);
		mVisualOverride = visualOverride;
	}

	override public function destroy() {
		mVisualOverride = null;
		super.destroy();
	}

	override public function getAssetPath():String {
		return mVisualOverride.hasAtlasPath() ? DBFacade.buildFullDownloadPath(mVisualOverride.ToAtlasPath) : super.getAssetPath();
	}

	override public function getSpriteSheetClassName(anim:String):String {
		return mVisualOverride.To + "_" + anim + ".png";
	}

	override public function getMovieClipClassName():String {
		return mVisualOverride.To;
	}

	override public function get_assetClassName():String {
		return mVisualOverride.To;
	}
}
