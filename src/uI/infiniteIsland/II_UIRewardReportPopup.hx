package uI.infiniteIsland;

import brain.assetRepository.SwfAsset;
import brain.event.EventListeners;
import brain.render.MovieClipRenderController;
import brain.utils.TextUtil;
import brain.utils.Timers;
import facade.DBFacade;
import facade.Locale;
import gameMasterDictionary.GMChest;
import gameMasterDictionary.GMDoober;
import generatedCode.InfiniteRewardData;
import uI.popup.DBUIPopup;
import flash.display.DisplayObject;
import flash.display.MovieClip;
import flash.events.TimerEvent;
import flash.filters.ColorMatrixFilter;
import flash.text.TextField;
import flash.utils.Timer;

class II_UIRewardReportPopup extends DBUIPopup {
	static inline final SWF_SCREEN_PATH = "Resources/Art2D/UI/db_UI_screens.swf";

	static inline final REPORT_POPUP_CLASS_NAME = "infinite_bonusRewards_popup";

	static inline final NEWREWARD_POPUP_CLASS_NAME = "nextfloor_infinite_popup";

	static inline final SWF_DOOBER_PATH = "Resources/Art2D/UI/db_UI_doobers.swf";

	static inline final SWF_ITEM_PATH = "Resources/Art2D/Icons/Items/db_icons_items.swf";

	var mNewDooberId:Int = 0;

	var mFloorGold:Int = 0;

	var mTotalGold:Int = 0;

	var mRewardData:Vector<InfiniteRewardData>;

	var mNextGoldFloor:Int = 0;

	var mNextChestFloor:Int = 0;

	var mAvStartScore:Int = 0;

	var mCurrentFloorNum:Int = 0;

	var mRewardChests:Vector<MovieClip>;

	var mRewardSlots:Vector<MovieClip>;

	var mRewardSlotLabels:Vector<TextField>;

	var mDooberAsset:SwfAsset;

	var mItemAsset:SwfAsset;

	var mTimeRemaining:Float = Math.NaN;

	var mCountDownTimer:Timer;

	public function new(dbFacade:DBFacade, rewardData:Vector<InfiniteRewardData>, avStartScore:Int, totalGold:Int, floorGold:Int, currentFloorNum:Int,
			timeToShow:Float = 3, titleText:String = "", content:ASAny = null, allowClose:Bool = true, wantCurtain:Bool = true,
			closeCallback:ASFunction = null, useOriginalPopUp:Bool = false) {
		mFloorGold = floorGold;
		mTotalGold = totalGold;
		mCurrentFloorNum = currentFloorNum;
		mAvStartScore = avStartScore;
		mTimeRemaining = timeToShow;
		if (floorGold == 0 && mCurrentFloorNum != 0) {
			mNextGoldFloor = avStartScore + 1;
		}
		mRewardData = rewardData;
		var _loc14_:InfiniteRewardData;
		final __ax4_iter_383 = mRewardData;
		if (checkNullIteratee(__ax4_iter_383))
			for (_tmp_ in __ax4_iter_383) {
				_loc14_ = _tmp_;
				if (_loc14_.status == 3) {
					mNewDooberId = (_loc14_.dooberId : Int);
				}
				if (_loc14_.status == 0) {
					mNextChestFloor = (_loc14_.floorNumber : Int);
					break;
				}
			}
		super(dbFacade, "INFINITE_REWARD_REPORT_POPUP", titleText, content, allowClose, wantCurtain, closeCallback, useOriginalPopUp);
	}

	override function setupUI(swfAsset:SwfAsset, titleText:String, content:ASAny, allowClose:Bool, closeCallback:ASFunction) {
		super.setupUI(swfAsset, titleText, content, allowClose, closeCallback);
		mRewardSlots = new Vector<MovieClip>();
		mRewardSlots.push(ASCompat.coerce((mPopup : ASAny).loot_01, flash.display.MovieClip));
		mRewardSlots.push(ASCompat.coerce((mPopup : ASAny).loot_02, flash.display.MovieClip));
		mRewardSlots.push(ASCompat.coerce((mPopup : ASAny).loot_03, flash.display.MovieClip));
		mRewardSlots.push(ASCompat.coerce((mPopup : ASAny).loot_04, flash.display.MovieClip));
		mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/UI/db_UI_doobers.swf"), doobersLoaded);
	}

	function doobersLoaded(swfAsset:SwfAsset) {
		mDooberAsset = swfAsset;
		mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/Icons/Items/db_icons_items.swf"), itemsLoaded);
	}

	function itemsLoaded(swfAsset:SwfAsset) {
		mItemAsset = swfAsset;
		init();
	}

	function init() {
		var __ax4_iter_385:Vector<InfiniteRewardData>;
		var _loc5_:InfiniteRewardData = null;
		var _loc1_ = false;
		var _loc11_:GMDoober = null;
		var _loc7_:GMChest = null;
		var _loc13_:Dynamic = null;
		var _loc3_:MovieClip = null;
		var _loc6_:MovieClipRenderController = null;
		var _loc9_:GMDoober = null;
		var _loc2_:Dynamic = null;
		var _loc10_:MovieClip = null;
		var _loc8_:MovieClipRenderController = null;
		var _loc12_ = 0;
		mRewardChests = new Vector<MovieClip>();
		var _loc14_ = 0;
		_loc14_ = mTotalGold;
		var _loc4_ = 0;
		final __ax4_iter_384 = mRewardData;
		if (checkNullIteratee(__ax4_iter_384))
			for (_tmp_ in __ax4_iter_384) {
				_loc5_ = _tmp_;
				if (_loc4_ < mRewardSlots.length) {
					_loc1_ = false;
					if (_loc5_.status == 0) {
						continue;
					}
					if (_loc5_.status == 1) {
						_loc1_ = true;
					}
					_loc11_ = ASCompat.coerce(mDBFacade.gameMaster.dooberById.itemFor(_loc5_.dooberId), gameMasterDictionary.GMDoober);
					_loc7_ = ASCompat.coerce(mDBFacade.gameMaster.chestsById.itemFor(_loc11_.ChestId), gameMasterDictionary.GMChest);
					_loc13_ = mItemAsset.getClass(_loc7_.IconName);
					_loc3_ = ASCompat.coerce(ASCompat.createInstance(_loc13_, []), flash.display.MovieClip);
					_loc6_ = new MovieClipRenderController(mDBFacade, _loc3_);
					_loc6_.loop = false;
					_loc6_.stop();
					if (_loc4_ == 0) {
						_loc3_.scaleY = 0.55;
						_loc3_.scaleX = 0.55;
						_loc3_.y += 0;
						_loc3_.x -= 0;
					} else {
						_loc3_.scaleY = 0.65;
						_loc3_.scaleX = 0.65;
						_loc3_.y += 0;
						_loc3_.x -= 0;
					}
					if (_loc1_) {
						desaturate(_loc3_);
					}
					mRewardSlots[_loc4_].addChild(_loc3_);
					ASCompat.setProperty((mRewardSlots[_loc4_] : ASAny).loot, "visible", false);
					mRewardChests.push(_loc3_);
				}
				_loc4_++;
			}
		ASCompat.setProperty((mPopup : ASAny).label_next_bonus_chest, "text", "");
		if (mFloorGold != 0 || mNewDooberId != 0) {
			if (mNewDooberId != 0) {
				_loc9_ = ASCompat.coerce(mDBFacade.gameMaster.dooberById.itemFor(mNewDooberId), gameMasterDictionary.GMDoober);
				_loc2_ = mDooberAsset.getClass(_loc9_.AssetClassName);
				if (_loc2_ != null) {
					_loc10_ = ASCompat.coerce(ASCompat.createInstance(_loc2_, []), flash.display.MovieClip);
					_loc8_ = new MovieClipRenderController(mDBFacade, _loc10_);
					_loc10_.scaleY = 0.38;
					_loc10_.scaleX = 0.38;
					_loc10_.y += 12;
					_loc8_.play((0 : UInt), true);
					(mPopup : ASAny).loot_00.addChild(_loc10_);
				}
				ASCompat.setProperty((mPopup : ASAny).coin_center, "visible", false);
				ASCompat.setProperty((mPopup : ASAny).label_coin_count_center, "visible", false);
			} else {
				ASCompat.setProperty((mPopup : ASAny).coin, "visible", false);
				ASCompat.setProperty((mPopup : ASAny).label_coin_count, "visible", false);
				TextUtil.setText(ASCompat.coerce((mPopup : ASAny).label_next_bonus_chest, flash.text.TextField),
					Locale.getString("INFINITE_TILL_REWARD") + Std.string(mNextChestFloor));
			}
			ASCompat.setProperty((mPopup : ASAny).loot_00_center, "visible", false);
			ASCompat.setProperty((mPopup : ASAny).loot_00.loot, "visible", false);
			TextUtil.setText(ASCompat.coerce((mPopup : ASAny).label_coin_count_total, flash.text.TextField), "x" + Std.string(mTotalGold));
			TextUtil.setText(ASCompat.coerce((mPopup : ASAny).label_coin_count, flash.text.TextField), "x" + Std.string(mFloorGold));
			TextUtil.setText(ASCompat.coerce((mPopup : ASAny).label_coin_count_center, flash.text.TextField), "x" + Std.string(mFloorGold));
		} else {
			Locale.setText(ASCompat.coerce((mPopup : ASAny).label, flash.text.TextField), "INFINITE_BEAT");
			ASCompat.setProperty((mPopup : ASAny).label_loot_01, "text", "");
			ASCompat.setProperty((mPopup : ASAny).label_loot_02, "text", "");
			ASCompat.setProperty((mPopup : ASAny).label_loot_03, "text", "");
			ASCompat.setProperty((mPopup : ASAny).label_loot_04, "text", "");
			mRewardSlotLabels = new Vector<TextField>();
			mRewardSlotLabels.push(ASCompat.coerce((mPopup : ASAny).label_loot_01, flash.text.TextField));
			mRewardSlotLabels.push(ASCompat.coerce((mPopup : ASAny).label_loot_02, flash.text.TextField));
			mRewardSlotLabels.push(ASCompat.coerce((mPopup : ASAny).label_loot_03, flash.text.TextField));
			mRewardSlotLabels.push(ASCompat.coerce((mPopup : ASAny).label_loot_04, flash.text.TextField));
			_loc4_ = 0;
			__ax4_iter_385 = mRewardData;
			if (checkNullIteratee(__ax4_iter_385))
				for (_tmp_ in __ax4_iter_385) {
					_loc5_ = _tmp_;
					if (_loc5_.status == 1 && _loc5_.floorNumber == (mCurrentFloorNum : UInt)) {
						Locale.setText(mRewardSlotLabels[_loc4_], "INFINITE_ALREADY_REWARD");
					}
					_loc4_++;
				}
			ASCompat.setProperty((mPopup : ASAny).label_next_bonus_coins, "text", "");
			if (mNextChestFloor != 0) {
				TextUtil.setText(ASCompat.coerce((mPopup : ASAny).label_next_bonus_chest, flash.text.TextField),
					Locale.getString("INFINITE_TILL_REWARD") + Std.string(mNextChestFloor));
			}
			_loc12_ = mAvStartScore + 1;
			TextUtil.setText(ASCompat.coerce((mPopup : ASAny).label_next_bonus_coins, flash.text.TextField),
				Locale.getString("INFINITE_TILL_GOLD") + Std.string(_loc12_));
			TextUtil.setText(ASCompat.coerce((mPopup : ASAny).label_coin_count, flash.text.TextField), "x" + Std.string(mFloorGold));
		}
		if (mTimeRemaining > 0) {
			startCountdown();
		}
	}

	function startCountdown() {
		if (mCountDownTimer != null) {
			endCountdown();
		}
		mTimeRemaining -= 1;
		TextUtil.setText(ASCompat.coerce((mPopup : ASAny).countdown_bounce.countdown.countdown_text, flash.text.TextField),
			"" + ASCompat.floatToInt(mTimeRemaining));
		mCountDownTimer = Timers.create(1000, 0, "II_UIRewardReportPopup.mCountDownTimer");
		EventListeners.add(mCountDownTimer, "timer", tickCountdown);
		mCountDownTimer.start();
	}

	function endCountdown() {
		if (mCountDownTimer != null) {
			EventListeners.remove(mCountDownTimer, "timer", tickCountdown);
			mCountDownTimer.stop();
		}
	}

	function tickCountdown(event:TimerEvent) {
		TextUtil.setText(ASCompat.coerce((mPopup : ASAny).countdown_bounce.countdown.countdown_text, flash.text.TextField),
			"" + ASCompat.floatToInt(mTimeRemaining));
		if (mTimeRemaining <= 0) {
			endCountdown();
			destroy();
		}
		mTimeRemaining -= 1;
	}

	public function desaturate(obj:DisplayObject) {
		var _loc2_:Float = 0.212671;
		var _loc5_:Float = 0.71516;
		var _loc3_:Float = 0.072169;
		var _loc6_:Float = 0.7;
		var _loc4_:Float = 0.6;
		var _loc7_:Float = 0.5;
		var _loc8_:Array<ASAny> = [
			_loc2_ * _loc6_,
			_loc5_ * _loc6_,
			_loc3_ * _loc6_,
			0,
			0,
			_loc2_ * _loc4_,
			_loc5_ * _loc4_,
			_loc3_ * _loc4_,
			0,
			0,
			_loc2_ * _loc7_,
			_loc5_ * _loc7_,
			_loc3_ * _loc7_,
			0,
			0,
			0,
			0,
			0,
			1,
			0
		];
		obj.filters = cast([new ColorMatrixFilter(cast(_loc8_))]);
	}

	override function getSwfPath():String {
		return "Resources/Art2D/UI/db_UI_screens.swf";
	}

	override function waitsOnPlayer():Bool {
		return false;
	}

	override function getClassName():String {
		if (mFloorGold != 0 || mNewDooberId != 0) {
			return "nextfloor_infinite_popup";
		}
		return "infinite_bonusRewards_popup";
	}

	override public function destroy() {
		endCountdown();
		super.destroy();
	}
}
