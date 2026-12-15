package projectile;

import brain.assetRepository.StarlingAssetMapper;
import brain.clock.GameClock;
import brain.logger.Logger;
import brain.utils.ColorMatrix;
import brain.workLoop.LayerWorkComponent;
import brain.workLoop.LogicalWorkComponent;
import facade.DBFacade;
import dr_floor.FloorView;
import gameMasterDictionary.GMSkinVisualOverride;
import starling.SwfFallbackDebug;
import starling.extensions.animate.Animation;

class ProjectileView extends FloorView {
	var mLogicalWorkComponent:LogicalWorkComponent;

	var mProjectileGameObject:ProjectileGameObject;

	var mBodyClassName:String;

	var mStarlingRenderer:StarlingProjectileRenderer;

	var mStarlingSyncComponent:LayerWorkComponent;

	var mOnStage:Bool = false;

	var mBodyRotation:Float = 0;

	var mBodyScaleX:Float = 1;

	var mBodyScaleY:Float = 1;

	var mEffectRotation:Float = 0;

	var mCreationGameTime:Float = Math.NaN;

	public function new(facade:DBFacade, gameObject:ProjectileGameObject) {
		super(facade, gameObject);
		mProjectileGameObject = gameObject;
		mLogicalWorkComponent = new LogicalWorkComponent(mDBFacade, "ProjectileView");
		mBodyRotation = 0;
		mBodyScaleX = 1;
		mBodyScaleY = 1;
		mEffectRotation = 0;
	}

	override public function init() {
		super.init();
		if (mLogicalWorkComponent.gameClock != null) {
			mCreationGameTime = mLogicalWorkComponent.gameClock.gameTime;
		}
		loadProjectileAssets();
	}

	function effectDelayRemaining():Float {
		if (Math.isNaN(mCreationGameTime) || mLogicalWorkComponent.gameClock == null) {
			return mProjectileGameObject.effectTimeOffset;
		}
		var _loc1_ = mLogicalWorkComponent.gameClock.gameTime - mCreationGameTime;
		return Math.max(0, mProjectileGameObject.effectTimeOffset - _loc1_ / 1000);
	}

	function loadProjectileAssets() {
		var atlasPath:String;
		var atlasFolder = mProjectileGameObject.gmProjectile.AtlasPath;
		mBodyClassName = mProjectileGameObject.gmProjectile.ProjModel;
		var skin = mProjectileGameObject.parentActorSkin;
		var visualOverride = skin != null ? skin.visualOverride(GMSkinVisualOverride.CHANNEL_PROJECTILE, mBodyClassName) : null;
		if (visualOverride != null) {
			mBodyClassName = visualOverride.To;
			if (visualOverride.hasAtlasPath()) {
				atlasFolder = visualOverride.ToAtlasPath;
			}
		}
		atlasPath = ASCompat.stringAsBool(atlasFolder) ? DBFacade.buildFullDownloadPath(atlasFolder) : null;
		if (!ASCompat.stringAsBool(atlasPath)
			|| !ASCompat.stringAsBool(mProjectileGameObject.gmProjectile.ProjModel)
			|| mDBFacade.assetLoadingComponent == null
			|| mDBFacade.starlingLayerManager == null
			|| mDBFacade.starlingLayerManager.getLayer(mProjectileGameObject.layer) == null) {
			artMissing(atlasPath,
				!ASCompat.stringAsBool(atlasPath) ? "no AtlasPath in GameMaster data" : (!ASCompat.stringAsBool(mProjectileGameObject.gmProjectile.ProjModel) ? "no ProjModel in GameMaster data" : (mDBFacade.assetLoadingComponent == null ? "no asset loading component" : (mDBFacade.starlingLayerManager == null ? "no Starling layer manager (Stage3D not up)" : "no Starling layer for projectile layer "
					+ mProjectileGameObject.layer))));
			return;
		}
		mDBFacade.assetLoadingComponent.queueStarlingAssetsForPath(atlasPath, function() {
			if (mProjectileGameObject == null) {
				return;
			}
			onBodyAtlasLoaded(atlasPath);
		}, false, mProjectileGameObject.belongsToRemotePlayer,
			mProjectileGameObject.backgroundLoadTier);
	}

	function onBodyAtlasLoaded(atlasPath:String) {
		var effectAtlasPath:String;
		var effectAtlasKey:String;
		var bodyClassName = mBodyClassName;
		var atlasKey = StarlingAssetMapper.getActorAtlasKeyFromPath(atlasPath);
		var bodyAnimation = mDBFacade.assetLoadingComponent.createAnimationFromAtlas(atlasKey, bodyClassName);
		var bodyLabel:String = null;
		if (bodyAnimation == null) {
			bodyAnimation = mDBFacade.assetLoadingComponent.createAnimationFromAssetManager(atlasKey);
			if (bodyAnimation != null && bodyAnimation.getFrame(bodyClassName) >= 0) {
				bodyLabel = bodyClassName;
			} else if (bodyAnimation != null) {
				bodyAnimation.dispose();
				bodyAnimation = null;
			}
		}
		if (bodyAnimation == null) {
			artMissing(atlasPath, "no Starling animation for \'" + bodyClassName + "\' in atlas \'" + atlasKey + "\'");
			return;
		}
		if (mProjectileGameObject.effectName == null) {
			createStarlingRenderer(bodyAnimation, bodyLabel, null, null);
			return;
		}
		effectAtlasPath = DBFacade.buildFullDownloadPath(mProjectileGameObject.effectPath);
		effectAtlasKey = StarlingAssetMapper.getActorAtlasKeyFromPath(effectAtlasPath);
		if (effectAtlasKey == null) {
			Logger.warn("ProjectileView: no Starling atlas for trail " + effectAtlasPath + ", rendering body only");
			createStarlingRenderer(bodyAnimation, bodyLabel, null, null);
			return;
		}
		if (effectAtlasKey == atlasKey) {
			onEffectAtlasLoaded(bodyAnimation, bodyLabel, effectAtlasKey);
			return;
		}
		createStarlingRenderer(bodyAnimation, bodyLabel, null, null);
		mDBFacade.assetLoadingComponent.queueStarlingAssetsForPath(effectAtlasPath, function() {
			onLateEffectAtlasLoaded(effectAtlasKey);
		}, false, mProjectileGameObject.belongsToRemotePlayer,
			mProjectileGameObject.backgroundLoadTier);
	}

	function onEffectAtlasLoaded(bodyAnimation:Animation, bodyLabel:String, effectAtlasKey:String) {
		var _loc6_ = mProjectileGameObject.effectName;
		var _loc5_ = mDBFacade.assetLoadingComponent.createAnimationFromAtlas(effectAtlasKey, _loc6_);
		var _loc4_:String = null;
		if (_loc5_ == null) {
			_loc5_ = mDBFacade.assetLoadingComponent.createAnimationFromAssetManager(effectAtlasKey);
			if (_loc5_ != null && _loc5_.getFrame(_loc6_) >= 0) {
				_loc4_ = _loc6_;
			} else if (_loc5_ != null) {
				_loc5_.dispose();
				_loc5_ = null;
			}
		}
		if (_loc5_ == null) {
			Logger.warn("ProjectileView: no Starling trail " + _loc6_ + " in " + effectAtlasKey + ", rendering body only");
			createStarlingRenderer(bodyAnimation, bodyLabel, null, null);
			return;
		}
		createStarlingRenderer(bodyAnimation, bodyLabel, _loc5_, _loc4_);
	}

	function onLateEffectAtlasLoaded(effectAtlasKey:String) {
		if (mProjectileGameObject == null || mStarlingRenderer == null) {
			return;
		}
		var _loc4_ = mProjectileGameObject.effectName;
		var _loc3_ = mDBFacade.assetLoadingComponent.createAnimationFromAtlas(effectAtlasKey, _loc4_);
		var _loc2_:String = null;
		if (_loc3_ == null) {
			_loc3_ = mDBFacade.assetLoadingComponent.createAnimationFromAssetManager(effectAtlasKey);
			if (_loc3_ != null && _loc3_.getFrame(_loc4_) >= 0) {
				_loc2_ = _loc4_;
			} else if (_loc3_ != null) {
				_loc3_.dispose();
				_loc3_ = null;
			}
		}
		if (_loc3_ == null) {
			Logger.warn("ProjectileView: no Starling trail " + _loc4_ + " in " + effectAtlasKey + ", rendering body only");
			return;
		}
		if (!mStarlingRenderer.attachEffect(_loc3_, _loc2_)) {
			_loc3_.dispose();
			return;
		}
		startStarlingEffect();
	}

	function tearDownStarlingRenderer() {
		if (mStarlingSyncComponent != null) {
			mStarlingSyncComponent.destroy();
			mStarlingSyncComponent = null;
		}
		if (mStarlingRenderer != null) {
			mStarlingRenderer.destroy();
			mStarlingRenderer = null;
		}
	}

	function artMissing(atlasPath:String, reason:String) {
		var _loc3_ = mProjectileGameObject != null
			&& mProjectileGameObject.gmProjectile != null ? mProjectileGameObject.gmProjectile.ProjModel : "?";
		SwfFallbackDebug.report(mDBFacade, "PROJECTILE", _loc3_, atlasPath, "nothing drawn: " + reason, false);
	}

	function createStarlingRenderer(bodyAnimation:Animation, bodyLabel:String, effectAnimation:Animation, effectLabel:String) {
		var _loc6_ = Math.NaN;
		mStarlingRenderer = new StarlingProjectileRenderer(mDBFacade, mProjectileGameObject.gmProjectile.ProjModel + "_" + mProjectileGameObject.id,
			this.layer, bodyAnimation, bodyLabel, effectAnimation, effectLabel);
		if (mOnStage) {
			mStarlingRenderer.setLayer(this.layer);
			mStarlingRenderer.visible = mRoot.visible;
		} else {
			mStarlingRenderer.setLayer(0);
			mStarlingRenderer.visible = false;
		}
		var _loc7_ = mProjectileGameObject.gmProjectile.Tint;
		var _loc5_ = mProjectileGameObject.gmProjectile.Saturation;
		applyStarlingColor(_loc7_, _loc5_, true);
		if (effectAnimation != null) {
			startStarlingEffect();
		}
		if (mProjectileGameObject.weapon != null) {
			applyStarlingWeaponAesthetic();
		}
		if (mProjectileGameObject.rotationSpeed == 0) {
			if (mProjectileGameObject.shouldRotate) {
				mStarlingRenderer.setBodyRotation(mBodyRotation = Math.atan2(mProjectileGameObject.velocity.y,
					mProjectileGameObject.velocity.x) * 180 / 3.141592653589793);
			}
		} else {
			mLogicalWorkComponent.doEveryFrame(updateRotation);
		}
		syncStarlingTransform();
		mStarlingRenderer.play();
		mStarlingSyncComponent = new LayerWorkComponent(mDBFacade, "ProjectileView");
		mStarlingSyncComponent.doEveryFrame(onStarlingSyncFrame);
	}

	function startStarlingEffect() {
		var _loc2_ = mProjectileGameObject.gmProjectile.TrailTint;
		var _loc3_ = mProjectileGameObject.gmProjectile.TrailSaturation;
		applyStarlingColor(_loc2_, _loc3_, false);
		var _loc1_ = effectDelayRemaining();
		if (_loc1_ > 0) {
			mStarlingRenderer.setEffectVisible(false);
			mLogicalWorkComponent.doLater(_loc1_, showStarlingEffect);
		} else {
			showStarlingEffect();
		}
	}

	function applyStarlingColor(tint:Float, saturation:Float, isBody:Bool) {
		if (mStarlingRenderer == null) {
			return;
		}
		if (tint == 0 && saturation == 1) {
			if (isBody) {
				mStarlingRenderer.clearBodyColorFilter();
			} else {
				mStarlingRenderer.clearEffectColorFilter();
			}
			return;
		}
		var _loc4_ = new ColorMatrix();
		_loc4_.adjustHue(tint);
		_loc4_.adjustSaturation(saturation);
		if (isBody) {
			mStarlingRenderer.setBodyColorFilter(_loc4_.matrix);
		} else {
			mStarlingRenderer.setEffectColorFilter(_loc4_.matrix);
		}
	}

	function applyStarlingWeaponAesthetic() {
		var _loc1_:Array<ASAny> = null;
		if (mStarlingRenderer == null || mProjectileGameObject.weapon == null) {
			return;
		}
		var _loc4_ = mProjectileGameObject.weapon.weaponAesthetic;
		var _loc7_ = mProjectileGameObject.weapon.collisionScale();
		mBodyScaleX = 1;
		mBodyScaleY = 1;
		if (_loc4_.HasColor) {
			_loc1_ = [
				_loc4_.ItemR,
				0,
				0,
				0,
				_loc4_.ItemRAdd,
				0,
				_loc4_.ItemG,
				0,
				0,
				_loc4_.ItemGAdd,
				0,
				0,
				_loc4_.ItemB,
				0,
				_loc4_.ItemBAdd,
				0,
				0,
				0,
				1,
				0
			];
			mStarlingRenderer.setBodyColorFilter(_loc1_);
		}
		var _loc6_ = (0 : UInt);
		var _loc2_:Float = 1;
		var _loc5_:Float = 0;
		var _loc3_ = false;
		if (mProjectileGameObject.weapon.gmRarity.HasGlow) {
			_loc6_ = mProjectileGameObject.weapon.gmRarity.GlowColor;
			_loc2_ = 0.5 * mProjectileGameObject.weapon.gmRarity.GlowStr * _loc7_;
			_loc5_ = mProjectileGameObject.weapon.gmRarity.GlowDist * _loc7_;
			_loc3_ = true;
		} else if (_loc4_.HasGlow) {
			_loc6_ = _loc4_.GlowColor;
			_loc2_ = _loc4_.GlowStr;
			_loc5_ = _loc4_.GlowDist;
			_loc3_ = true;
		}
		if (_loc3_ && _loc5_ > 0) {
			mStarlingRenderer.setBodyGlowFilter(_loc6_, _loc2_, _loc5_, 1);
		}
	}

	function showStarlingEffect(gameClock:GameClock = null) {
		if (mStarlingRenderer == null) {
			return;
		}
		mEffectRotation = Math.atan2(mProjectileGameObject.velocity.y, mProjectileGameObject.velocity.x) * 180 / 3.141592653589793;
		mStarlingRenderer.setEffectRotation(mEffectRotation);
		mStarlingRenderer.setEffectVisible(true);
	}

	function onStarlingSyncFrame(clock:GameClock) {
		syncStarlingTransform();
	}

	function syncStarlingTransform() {
		if (mStarlingRenderer == null || mProjectileGameObject == null) {
			return;
		}
		var _loc1_ = mProjectileGameObject.weapon != null ? mProjectileGameObject.weapon.collisionScale() : 1;
		mStarlingRenderer.setTransform(mRoot.x, mRoot.y, mBodyScaleX * _loc1_, mBodyScaleY * _loc1_, mRoot.alpha);
		mStarlingRenderer.setBodyRotation(mBodyRotation);
		if (mStarlingRenderer.visible != (mOnStage && mRoot.visible)) {
			mStarlingRenderer.visible = mOnStage && mRoot.visible;
		}
	}

	function updateRotation(gameClock:GameClock) {
		mBodyRotation += mProjectileGameObject.rotationSpeed * mLogicalWorkComponent.gameClock.tickLength;
		if (mStarlingRenderer != null) {
			mStarlingRenderer.setBodyRotation(mBodyRotation);
		}
	}

	public function setRotation(newRotation:Float) {
		mBodyRotation = newRotation;
		if (mStarlingRenderer != null) {
			mStarlingRenderer.setBodyRotation(newRotation);
		}
	}

	override public function addToStage() {
		super.addToStage();
		mOnStage = true;
		if (mStarlingRenderer != null) {
			mStarlingRenderer.setLayer(this.layer);
			mStarlingRenderer.visible = mRoot.visible;
		}
	}

	override public function removeFromStage() {
		mOnStage = false;
		if (mStarlingRenderer != null) {
			mStarlingRenderer.setLayer(0);
			mStarlingRenderer.visible = false;
		}
		super.removeFromStage();
	}

	override public function destroy() {
		tearDownStarlingRenderer();
		mLogicalWorkComponent.destroy();
		mLogicalWorkComponent = null;
		mProjectileGameObject = null;
		super.destroy();
	}
}
