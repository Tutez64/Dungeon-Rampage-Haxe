package actor.buffs;

import actor.ActorGameObject;
import actor.ActorView;
import brain.render.tweens.TweenHandle;
import brain.utils.MemoryTracker;
import facade.DBFacade;
import dr_floor.FloorObject;
import gameMasterDictionary.GMBuff;
import gameMasterDictionary.GMSkinVisualOverride;
import gameMasterDictionary.StatVector;

class BuffGameObject extends FloorObject {
	var mData:GMBuff;

	var mParentView:ActorView;

	var mBuffView:BuffView;

	var mActorGameObject:ActorGameObject;

	public var instanceCount:UInt = (1 : UInt);

	public var buffId:UInt = 0;

	public var atlasPath:String;

	public var className:String;

	public var deltaValues:StatVector;

	public var mSortLayer:String;

	public var mCameraTweenMax:TweenHandle;

	public function new(facade:DBFacade, actorGameObject:ActorGameObject, actorView:ActorView, id:UInt, remoteId:UInt = (0 : UInt),
			attackerId:UInt = (0 : UInt)) {
		mActorGameObject = actorGameObject;
		mParentView = actorView;
		buffId = id;
		mData = ASCompat.coerce(facade.gameMaster.buffById.itemFor(buffId), gameMasterDictionary.GMBuff);
		var _loc7_ = mData.VFXAtlasPath;
		this.className = mData.VFX;
		var _loc8_ = attackerVisualOverride(facade, attackerId, this.className);
		if (_loc8_ != null) {
			this.className = _loc8_.To;
			if (_loc8_.hasAtlasPath()) {
				_loc7_ = _loc8_.ToAtlasPath;
			}
		}
		this.atlasPath = DBFacade.buildFullDownloadPath(_loc7_);
		this.deltaValues = mData.DeltaValues;
		this.mSortLayer = mData.SortLayer;
		super(facade, remoteId);
		position = mActorGameObject.position;
	}

	static function attackerVisualOverride(facade:DBFacade, attackerId:UInt, vfx:String):GMSkinVisualOverride {
		if (attackerId == 0 || !ASCompat.stringAsBool(vfx)) {
			return null;
		}
		var _loc4_ = facade.gameObjectManager.getReferenceFromId(attackerId);
		var _loc5_ = ASCompat.reinterpretAs(_loc4_, ActorGameObject);
		if (_loc5_ == null || _loc5_.gmSkin == null) {
			return null;
		}
		return _loc5_.gmSkin.visualOverride(GMSkinVisualOverride.CHANNEL_BUFF_VFX, vfx);
	}

	override public function destroy() {
		if (mActorGameObject.isOwner && mData.ShakeLocalCamera) {
			this.mDBFacade.camera.removeShakes();
			mDBFacade.mTween.killTween(mCameraTweenMax);
		}
		mData = null;
		mParentView = null;
		if (mBuffView != null) {
			mBuffView.destroy();
		}
		mBuffView = null;
		mActorGameObject = null;
		deltaValues = null;
		super.destroy();
	}

	@:isVar public var Ability(get, never):UInt;

	public function get_Ability():UInt {
		return mData.Ability;
	}

	@:isVar public var ExpMult(get, never):Float;

	public function get_ExpMult():Float {
		return mData.Exp;
	}

	@:isVar public var EventExpMult(get, never):Float;

	public function get_EventExpMult():Float {
		return mData.EventExp;
	}

	@:isVar public var attackCooldownMultiplier(get, never):Float;

	public function get_attackCooldownMultiplier():Float {
		return mData.AttackCooldownMultiplier;
	}

	@:isVar public var GoldMult(get, never):Float;

	public function get_GoldMult():Float {
		return mData.Gold;
	}

	@:isVar public var CanSwapDisplay(get, never):Bool;

	public function get_CanSwapDisplay():Bool {
		return mData.SwapDisplay;
	}

	override function buildView() {
		mBuffView = new BuffView(mDBFacade, this, mParentView, mData.TintColor, mData.TintAmountF, mData.Scale, mData.ScaleStartDelay,
			mData.ScaleUpIncrementTime, mData.ScaleUpIncrementScale);
		MemoryTracker.track(mBuffView, "BuffView - created in BuffGameObject.buildView()");
		this.view = mBuffView;
		if (mActorGameObject.isOwner) {
			if (mData.ShakeLocalCamera) {
				mCameraTweenMax = this.mDBFacade.camera.shakeX(mData.Duration, 10, (ASCompat.floatToInt(mData.Duration * 2) : UInt));
			}
			if (mData.ShowInHUD) {
				mBuffView.showInHUD();
			}
		}
	}

	public function updateInstanceCountOnHud() {
		if (mData.ShowInHUD) {
			mDBFacade.hud.updateBuffInstance(this);
		}
	}

	@:isVar public var buffView(get, never):BuffView;

	public function get_buffView():BuffView {
		return mBuffView;
	}

	@:isVar public var actorGameObject(get, never):ActorGameObject;

	public function get_actorGameObject():ActorGameObject {
		return mActorGameObject;
	}

	@:isVar public var buffData(get, never):GMBuff;

	public function get_buffData():GMBuff {
		return mData;
	}
}
