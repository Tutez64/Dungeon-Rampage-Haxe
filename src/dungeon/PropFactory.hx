package dungeon;

import brain.assetRepository.AssetLoadingComponent;
import brain.assetRepository.StarlingAssetMapper;
import brain.logger.Logger;
import collections.Map;
import facade.DBFacade;
import gameMasterDictionary.GMProp;
import starling.SwfFallbackDebug;
import starling.extensions.animate.Animation;
import starling.textures.Texture;

class PropFactory {
	var mDBFacade:DBFacade;

	var mLibraryJson:Array<ASAny>;

	var mConstantToJsonMap:Map;

	var mAssetClassToJsonMap:Map;

	var mAssetLoadingComponent:AssetLoadingComponent;

	public function new(facade:DBFacade, libraryJson:Array<ASAny>) {
		mDBFacade = facade;
		mLibraryJson = libraryJson;
		mConstantToJsonMap = new Map();
		mAssetClassToJsonMap = new Map();
		mAssetLoadingComponent = facade.assetLoadingComponent;
		buildLibraryMap();
	}

	public function destroy() {
		mDBFacade = null;
		mLibraryJson = null;
		mConstantToJsonMap.clear();
		mConstantToJsonMap = null;
		mAssetClassToJsonMap.clear();
		mAssetClassToJsonMap = null;
		mAssetLoadingComponent = null;
	}

	function buildLibraryMap() {
		var _loc2_ = 0;
		var _loc1_:ASObject = null;
		while (_loc2_ < mLibraryJson.length) {
			_loc1_ = mLibraryJson[_loc2_];
			mConstantToJsonMap.add(_loc1_.constant, _loc1_);
			if (_loc1_.assetClassName != null) {
				mAssetClassToJsonMap.add(_loc1_.assetClassName, _loc1_);
			}
			_loc2_++;
		}
	}

	public function getNavCollisionJson(constant:String):Array<ASAny> {
		var _loc2_:ASObject = mConstantToJsonMap.itemFor(constant);
		if (ASCompat.toBool(_loc2_)) {
			return ASCompat.coerce(_loc2_.navCollisions, Array);
		}
		return null;
	}

	public function getNavCollisionTriggerOffJson(constant:String):Array<ASAny> {
		var _loc2_:ASObject = mConstantToJsonMap.itemFor(constant);
		if (ASCompat.toBool(_loc2_)) {
			return ASCompat.coerce(_loc2_.navCollisions_off, Array);
		}
		return null;
	}

	public function isPropAnimated(assetClassName:String):Bool {
		var _loc2_:ASObject = mAssetClassToJsonMap.itemFor(assetClassName);
		if (ASCompat.toBool(_loc2_) && _loc2_.hasOwnProperty("isAnimated")) {
			return ASCompat.toBool(_loc2_.isAnimated);
		}
		return false;
	}

	public function createProp(constant:String, artMissingCallback:ASFunction, textureLoadedCallback:ASFunction = null,
			animationLoadedCallback:ASFunction = null) {
		var atlasPath:String;
		var assetClassName:String;
		var isAnimated:Bool;
		var libraryKey:String;
		var gmProp = ASCompat.dynamicAs(mDBFacade.gameMaster.propByConstant.itemFor(constant), GMProp);
		if (gmProp == null) {
			Logger.warn("createProp constant not found in GM data: " + constant);
			return;
		}
		atlasPath = DBFacade.buildFullDownloadPath(gmProp.AtlasPath);
		assetClassName = gmProp.AssetClassName;
		isAnimated = isPropAnimated(assetClassName);
		libraryKey = StarlingAssetMapper.getBiomeKeyFromPath(atlasPath);
		mAssetLoadingComponent.queueStarlingAssetsForProps(atlasPath, isAnimated ? [assetClassName] : [], function() {
			var _loc3_:Animation = null;
			var _loc2_:Texture = null;
			if (mAssetLoadingComponent == null) {
				return;
			}
			var _loc1_:String = null;
			if (isAnimated) {
				_loc3_ = mAssetLoadingComponent.createAnimationFromAtlas(StarlingAssetMapper.getActorAtlasKeyFromPath(atlasPath), assetClassName);
				if (_loc3_ == null) {
					_loc3_ = mAssetLoadingComponent.createAnimationFromAssetManager(assetClassName, libraryKey);
				}
				if (_loc3_ != null && animationLoadedCallback != null) {
					animationLoadedCallback(_loc3_);
					return;
				}
				_loc1_ = _loc3_ == null ? "no Starling animation for animated prop" : "animation resolved but no animationLoadedCallback was provided";
			} else {
				_loc2_ = mAssetLoadingComponent.getTextureFromAssetManager(assetClassName, libraryKey);
				if (_loc2_ != null && textureLoadedCallback != null) {
					textureLoadedCallback(_loc2_);
					return;
				}
				_loc1_ = _loc2_ == null ? "no atlas texture for static prop" : "texture resolved but no textureLoadedCallback was provided";
			}
			SwfFallbackDebug.report(mDBFacade, "PROP", constant + " (" + assetClassName + ")", atlasPath, "nothing drawn: " + _loc1_);
			if (artMissingCallback != null) {
				artMissingCallback();
			}
		});
	}
}
