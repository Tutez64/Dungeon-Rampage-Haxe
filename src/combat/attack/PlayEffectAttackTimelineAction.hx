package combat.attack;

import actor.ActorGameObject;
import actor.ActorView;
import combat.weapon.WeaponGameObject;
import distributedObjects.DistributedDungeonFloor;
import effects.EffectIconInsert;
import facade.DBFacade;
import gameMasterDictionary.GMSkinVisualOverride;
import gameMasterDictionary.GMWeaponAesthetic;
import flash.geom.Vector3D;

class PlayEffectAttackTimelineAction extends PlayEffectTimelineAction {
	public static inline final TYPE = "attackEffect";

	public static inline final SWING_RIGHT = "attack_swingRight";

	public static inline final SWING_LEFT = "attack_swingLeft";

	public static inline final SWORD_TRAIL_DEFAULT_PREFIX = "db_fx_attack";

	var mActorPos:Vector3D;

	var mChargeTime:Float = Math.NaN;

	var mWeapon:WeaponGameObject;

	public function new(actorGameObject:ActorGameObject, actorView:ActorView, dbFacade:DBFacade, distributedDungeonFloor:DistributedDungeonFloor,
			weapon:WeaponGameObject, effectName:String, effectPath:String, xOffset:Float = 0, yOffset:Float = 0, headingOffset:Float = 0,
			headingOffsetAngle:Float = 0, playAtTarget:Bool = false, parentToActor:Bool = false, behindAvatar:Bool = false, scale:Float = 1,
			autoAdjustHeading:Bool = false, loop:Bool = false, layer:String = "sorted", managed:Bool = false, useTimelineSpeed:Bool = false,
			invertAngles:Bool = false, insertParentName:String = null, insertIconPath:String = null, insertIconName:String = null) {
		super(actorGameObject, actorView, dbFacade, effectName, effectPath, xOffset, yOffset, headingOffset, headingOffsetAngle, playAtTarget, parentToActor,
			behindAvatar, scale, autoAdjustHeading, loop, layer, managed, useTimelineSpeed, invertAngles, insertParentName, insertIconPath, insertIconName);
		mDistributedDungeonFloor = distributedDungeonFloor;
		mWeapon = weapon;
		var _loc25_ = mWeapon != null ? mWeapon.collisionScale() : 1;
		mScale *= _loc25_;
		mXOffset *= _loc25_;
		mYOffset *= _loc25_;
	}

	public static function buildFromJson(actorGameObject:ActorGameObject, actorView:ActorView, dbFacade:DBFacade,
			distributedDungeonFloor:DistributedDungeonFloor, actionObj:ASObject, weapon:WeaponGameObject):PlayEffectAttackTimelineAction {
		return new PlayEffectAttackTimelineAction(actorGameObject, actorView, dbFacade, distributedDungeonFloor, weapon, actionObj.name, actionObj.path,
			ASCompat.toNumberField(actionObj, "xOffset"), ASCompat.toNumberField(actionObj, "yOffset"), ASCompat.toNumberField(actionObj, "headingOffset"),
			ASCompat.toNumberField(actionObj, "headingOffsetAngle"), ASCompat.toBool(actionObj.playAtTarget), ASCompat.toBool(actionObj.parentToActor),
			ASCompat.toBool(actionObj.behindAvatar), ASCompat.toNumberField(actionObj, "scale"), ASCompat.toBool(actionObj.autoAdjustHeading),
			ASCompat.toBool(actionObj.loop), actionObj.layer, ASCompat.toBool(actionObj.managed), ASCompat.toBool(actionObj.useTimelineSpeed),
			ASCompat.toBool(actionObj.invertAngles), actionObj.insertParentName, actionObj.insertIconPath, actionObj.insertIconName);
	}

	override public function execute(timeline:ScriptTimeline) {
		var _loc5_:GMWeaponAesthetic = null;
		var _loc11_ = (0 : UInt);
		if (mPlayAtTarget && timeline.targetActor == null) {
			return;
		}
		if (useTimelineSpeed) {
			mPlayRate = timeline.playSpeed;
		}
		var _loc4_:ActorGameObject = null;
		if (mParentToActor) {
			_loc4_ = mActorGameObject;
		}
		var _loc8_ = calculatePositionBasedOnOffsets(timeline.targetActor);
		var _loc13_ = mEffectName.substring(0);
		var _loc10_ = mActorGameObject.heading;
		var _loc2_:Float = 0;
		var _loc12_:Float = 0;
		if (mAutoAdjustHeading) {
			_loc2_ = _loc10_;
		}
		var _loc6_:ASObject = {};
		if (mInvertAngles) {
			_loc10_ += 180;
		}
		if (mEffectName.indexOf("_angle") >= 0) {
			if (mActorGameObject.currentWeapon != null) {
				_loc5_ = mActorGameObject.currentWeapon.weaponAesthetic;
			}
			if (_loc5_ != null && ASCompat.stringAsBool(_loc5_.SwordTrailOverride)) {
				_loc13_ = StringTools.replace(_loc13_, "db_fx_attack", _loc5_.SwordTrailOverride);
			}
			_loc6_ = convertAngleForEffectName(ASCompat.floatToInt(_loc10_));
			_loc13_ += _loc6_.string;
			if (_loc13_.indexOf("swing_angle") >= 0) {
				if (mActorGameObject.actorView.currentAnim == "attack_swingRight") {
					_loc13_ += "_right";
				} else {
					_loc13_ += "_left";
				}
			}
		}
		if (ASCompat.toBool(_loc6_.flip)) {
			_loc12_ = 180;
		}
		var _loc9_ = mEffectPath;
		var _loc3_ = mActorGameObject.gmSkin != null ? mActorGameObject.gmSkin.visualOverride(GMSkinVisualOverride.CHANNEL_EFFECT, _loc13_) : null;
		if (_loc3_ != null) {
			_loc13_ = _loc3_.To;
			if (_loc3_.hasAtlasPath()) {
				_loc9_ = _loc3_.ToAtlasPath;
			}
		}
		var _loc7_ = mDoIconInsert ? new EffectIconInsert(mInsertIconPath, mInsertIconName, mInsertParentName) : null;
		_loc11_ = mActorGameObject.distributedDungeonFloor.effectManager.playEffect(DBFacade.buildFullDownloadPath(_loc9_), _loc13_, _loc8_, _loc4_,
			mBehindAvatar, mScale, 0, 0, _loc12_, _loc2_, mLoop, mLayer, mManaged, mPlayRate, _loc7_);
		if (mManaged) {
			timeline.mManagedEffects.add(_loc11_);
		}
	}

	public function convertAngleForEffectName(angle:Int):ASObject {
		var _loc3_:ASObject = {
			"string": "",
			"flip": true
		};
		if (angle < 0) {
			angle = 360 + angle;
		}
		var _loc2_ = angle % 45;
		if (_loc2_ > 22) {
			angle += 45 - _loc2_;
		} else {
			angle -= _loc2_;
		}
		if (angle == 0 || angle == 360) {
			ASCompat.setProperty(_loc3_, "string", "180");
		} else if (angle == 45) {
			ASCompat.setProperty(_loc3_, "string", "135");
		} else if (angle == 315) {
			ASCompat.setProperty(_loc3_, "string", "225");
		} else {
			ASCompat.setProperty(_loc3_, "flip", false);
			ASCompat.setProperty(_loc3_, "string", Std.string(angle));
		}
		return _loc3_;
	}

	override public function destroy() {
		mWeapon = null;
		super.destroy();
	}
}
