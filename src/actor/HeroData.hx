package actor;

import distributedObjects.HeroGameObject;
import facade.DBFacade;
import gameMasterDictionary.GMSkin;

class HeroData extends ActorData {
	var mHeroGameObject:HeroGameObject;

	var mGMSkin:GMSkin;

	public function new(facade:DBFacade, heroGameObject:HeroGameObject, gmSkin:GMSkin) {
		super(facade, heroGameObject);
		mHeroGameObject = heroGameObject;
		mGMSkin = gmSkin;
	}

	override public function getAssetPath():String {
		return ASCompat.stringAsBool(mGMSkin.AtlasPath) ? DBFacade.buildFullDownloadPath(mGMSkin.AtlasPath) : null;
	}

	override public function getSpriteSheetClassName(anim:String):String {
		return mGMSkin.AssetClassName + "_" + anim + ".png";
	}

	override public function getMovieClipClassName():String {
		return mGMSkin.AssetClassName;
	}

	override public function getOffSpriteSheetClassName(anim:String):String {
		return mGMSkin.AssetClassName + "_off_" + anim + ".png";
	}

	override public function getOffMovieClipClassName():String {
		return ASCompat.stringAsBool(mGMSkin.AssetClassName) ? mGMSkin.AssetClassName + "_off" : "";
	}

	override public function get_assetClassName():String {
		return mGMSkin.AssetClassName;
	}

	override public function get_spriteWidth():Float {
		return mGMSkin.SpriteWidth > 0 ? mGMSkin.SpriteWidth : super.spriteWidth;
	}

	override public function get_spriteHeight():Float {
		return mGMSkin.SpriteHeight > 0 ? mGMSkin.SpriteHeight : super.spriteHeight;
	}

	override public function get_hue():Float {
		return mGMSkin.Hue;
	}

	override public function get_saturation():Float {
		return mGMSkin.Saturation;
	}

	override public function get_brightness():Float {
		return mGMSkin.Brightness;
	}

	override public function get_scale():Float {
		return mGMSkin.Scale;
	}

	override public function get_hitSound():String {
		return mGMSkin.HitSound;
	}

	override public function get_hitVolume():Float {
		return mGMSkin.HitVol;
	}

	override public function get_deathSound():String {
		return mGMSkin.DeathSound;
	}

	override public function get_deathVolume():Float {
		return mGMSkin.DeathVol;
	}
}
