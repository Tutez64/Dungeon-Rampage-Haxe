package starling;

import brain.assetRepository.AssetLoadingComponent;
import brain.assetRepository.StarlingAssetMapper;
import brain.logger.Logger;
import brain.starling.*;
import collections.Map;
import facade.DBFacade;
import gameMasterDictionary.GMProp;
import starling.display.Image;
import starling.extensions.animate.Animation;
import starling.textures.Texture;

class StarlingViewFactory {
	static inline final DEFAULT_TARGET_LAYER = -1;

	var mFacade:DBFacade;

	var mAssetLoadingComponent:AssetLoadingComponent;

	var mStarlingLayerManager:StarlingLayerManager;

	var mLibraryMap:Map;

	var mDisposed:Bool = false;

	var mFloorBackgrounds:ASDictionary<ASAny, ASAny>;

	public function new(inFacade:DBFacade) {
		mFacade = inFacade;
		mStarlingLayerManager = mFacade.starlingLayerManager;
		mAssetLoadingComponent = mFacade.assetLoadingComponent;
		mLibraryMap = new Map();
		mFloorBackgrounds = new ASDictionary<ASAny, ASAny>(true);
		buildLibraryMap();
	}

	@:isVar public var starlingLayerManager(get, never):StarlingLayerManager;

	public function get_starlingLayerManager():StarlingLayerManager {
		return mStarlingLayerManager;
	}

	@:isVar public var assetLoadingComponent(get, never):AssetLoadingComponent;

	public function get_assetLoadingComponent():AssetLoadingComponent {
		return mAssetLoadingComponent;
	}

	public function initializeBatch() {
		starlingLayerManager.cleanLayers();
	}

	function buildLibraryMap() {
		var _loc3_ = 0;
		var _loc1_:ASObject = null;
		var _loc2_ = mFacade.libraryJson;
		while (_loc3_ < _loc2_.length) {
			_loc1_ = _loc2_[_loc3_];
			mLibraryMap.add(_loc1_.constant, _loc1_);
			_loc3_++;
		}
	}

	public function getPivotJson(constant:String):ASObject {
		var _loc2_:ASObject = mLibraryMap.itemFor(constant);
		if (ASCompat.toBool(_loc2_)) {
			return _loc2_.pivot;
		}
		return null;
	}

	public function buildViewFromAsset(inMovieClipKey:String, inX:Float, inY:Float, inScaleX:Float, inScaleY:Float, inRotation:Float, inIsOnStage:Bool,
			inIsFiller:Bool = false, inOnPlaced:ASFunction = null) {
		var atlasPath:String;
		var assetClassName:String;
		var gmProp = ASCompat.dynamicAs(mFacade.gameMaster.propByConstant.itemFor(inMovieClipKey), GMProp);
		if (gmProp == null) {
			Logger.warn("createProp constant not found in GM data: " + inMovieClipKey);
			return;
		}
		atlasPath = DBFacade.buildFullDownloadPath(gmProp.AtlasPath);
		assetClassName = gmProp.AssetClassName;
		assetLoadingComponent.queueStarlingAssetsForPath(atlasPath, function() {
			if (mDisposed || mAssetLoadingComponent == null) {
				return;
			}
			var _loc2_ = mAssetLoadingComponent.getTextureFromAssetManager(assetClassName, StarlingAssetMapper.getBiomeKeyFromPath(atlasPath));
			if (_loc2_ == null) {
				SwfFallbackDebug.report(mFacade, "TILE", inMovieClipKey + " (" + assetClassName + ")", atlasPath,
					"nothing drawn: no Starling texture for tile background in the floor biome atlas", true);
				return;
			}
			var _loc1_ = onTextureAssetLoaded(_loc2_, inMovieClipKey, inX, inY, inScaleX, inScaleY, inRotation, inIsOnStage, 5, "none");
			placeBackground(_loc1_, inIsFiller);
			if (inOnPlaced != null) {
				inOnPlaced(_loc1_);
			}
		}, true);
	}

	public function onTextureAssetLoaded(inTexture:Texture, inMovieClipKey:String, inX:Float, inY:Float, inScaleX:Float, inScaleY:Float, inRotation:Float,
			inIsOnStage:Bool, inTargetLayer:Int = -1, inBlendMode:String = null):StarlingView {
		inTargetLayer = resolveTargetLayer(inTargetLayer, "onTextureAssetLoaded");
		var _loc13_ = new StarlingView(mFacade, inMovieClipKey);
		var _loc11_:Image = new StarlingSceneryImage(inTexture);
		_loc11_.name = inMovieClipKey;
		_loc11_.scaleX = inScaleX;
		_loc11_.scaleY = inScaleY;
		var _loc12_:ASObject = getPivotJson(inMovieClipKey);
		if (_loc12_ != null) {
			_loc11_.pivotX = ASCompat.toNumberField(_loc12_, "pivotX");
			_loc11_.pivotY = ASCompat.toNumberField(_loc12_, "pivotY");
		}
		_loc11_.touchable = false;
		_loc11_.pixelSnapping = false;
		if (inBlendMode != null) {
			_loc11_.blendMode = inBlendMode;
		}
		_loc11_.visible = true;
		_loc13_.image = _loc11_;
		_loc13_.x = inX;
		_loc13_.y = inY;
		_loc13_.rotation = inRotation;
		addChildToLayer(_loc13_, inTargetLayer);
		return _loc13_;
	}

	public function onAnimationLoaded(inAnimation:Animation, inMovieClipKey:String, inX:Float, inY:Float, inScaleX:Float, inScaleY:Float, inRotation:Float,
			inIsOnStage:Bool, inTargetLayer:Int = -1, inBlendMode:String = null):StarlingView {
		inTargetLayer = resolveTargetLayer(inTargetLayer, "onAnimationLoaded");
		var _loc11_ = new StarlingView(mFacade, inMovieClipKey);
		if (inBlendMode != null) {
			inAnimation.blendMode = inBlendMode;
		}
		_loc11_.animation = inAnimation;
		_loc11_.x = inX;
		_loc11_.y = inY;
		_loc11_.scaleX = inScaleX;
		_loc11_.scaleY = inScaleY;
		_loc11_.rotation = inRotation;
		addChildToLayer(_loc11_, inTargetLayer);
		return _loc11_;
	}

	function resolveTargetLayer(inTargetLayer:Int, inCallerName:String):Int {
		if (inTargetLayer == -1) {
			inTargetLayer = 10;
		}
		if (starlingLayerManager.getLayer(inTargetLayer) == null) {
			Logger.warn(inCallerName + ": no Starling layer for index " + inTargetLayer + ", falling back to SORTED");
			return 20;
		}
		return inTargetLayer;
	}

	function addChildToLayer(inChild:StarlingView, inLayer:Int) {
		starlingLayerManager.getLayer(inLayer).addChild(inChild);
		starlingLayerManager.markLayerDirty(inLayer);
	}

	function placeBackground(inChild:StarlingView, inIsFiller:Bool) {
		var _loc4_ = 0;
		var _loc5_ = inChild.parent;
		if (!inIsFiller) {
			mFloorBackgrounds[inChild] = true;
			_loc5_.setChildIndex(inChild, 0);
			return;
		}
		var _loc3_ = 0;
		_loc4_ = 0;
		while (_loc4_ < _loc5_.numChildren) {
			if (ASCompat.toBool(mFloorBackgrounds[_loc5_.getChildAt(_loc4_)])) {
				_loc3_++;
			}
			_loc4_++;
		}
		_loc5_.setChildIndex(inChild, _loc3_);
	}

	public function destroy() {
		mDisposed = true;
		mFacade = null;
		mAssetLoadingComponent = null;
		mStarlingLayerManager.cleanLayers();
		mStarlingLayerManager = null;
		mLibraryMap = null;
		mFloorBackgrounds = null;
	}
}
