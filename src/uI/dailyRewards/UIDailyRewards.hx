package uI.dailyRewards;

import brain.assetRepository.SwfAsset;
import brain.clock.GameClock;
import brain.event.EventListeners;
import brain.logger.Logger;
import brain.render.MovieClipRenderController;
import brain.sound.SoundAsset;
import brain.uI.UIButton;
import brain.utils.TextUtil;
import brain.utils.Timers;
import brain.jsonRPC.JSONRPCService;
import dBGlobals.DBGlobal;
import facade.DBFacade;
import facade.Locale;
import gameMasterDictionary.GMOffer;
import sound.DBSoundComponent;
import uI.popup.DBUIPopup;
import uI.popup.UICashPage;
import flash.display.DisplayObject;
import flash.display.MovieClip;
import flash.events.Event;
import flash.events.TimerEvent;
import flash.filters.ColorMatrixFilter;
import flash.filters.GlowFilter;
import flash.utils.Timer;

class UIDailyRewards extends DBUIPopup {
	public static inline final UI_DAILY_REWARD_SWF_PATH = "Resources/Art2D/UI/db_UI_daily_reward.swf";

	public static inline final DAILY_REWARD_GOLD_POPUP_CLASS_NAME = "UI_daily_rewards";

	public static inline final DAILY_REWARD_MYSTERY_BOX_POPUP_CLASS_NAME = "UI_daily_rewards_mysterybox";

	public static inline final DAILY_REWARD_SLOT_MOVIE_CLASS_NAME = "reveal_storageBox_slotMachine";

	public static inline final UI_ICON_SWF_PATH = "Resources/Art2D/Icons/Items/db_icons_items.swf";

	public static inline final COIN_SMALL_CLASS_NAME = "db_items_gems_small";

	public static inline final COIN_MEDIUM_CLASS_NAME = "db_items_gems_medium_static";

	public static inline final COIN_LARGE_CLASS_NAME = "db_items_gems_large_static";

	public static inline final COIN_SMALL_ANIM_CLASS_NAME = "db_items_gems_small_anim";

	public static inline final COIN_MEDIUM_ANIM_CLASS_NAME = "db_items_gems_medium";

	public static inline final COIN_LARGE_ANIM_CLASS_NAME = "db_items_gems_large";

	public static inline final MYSTERY_BOX_CLASS_NAME = "db_items_box_mystery";

	static inline final DAILY_POPUP_Y_BUFFER = 40;

	public static inline final millisecondsPerMinute = 60000;

	public static inline final millisecondsPerHour = 3600000;

	public static inline final millisecondsPerDay = 86400000;

	var mTownRoot:MovieClip;

	var mDailyRewardGoldPopup:MovieClip;

	var mDailyRewardMysteryBoxPopup:MovieClip;

	var mSlotMovie:MovieClip;

	var mCrewBonusController:MovieClipRenderController;

	var mSlotMovieController:MovieClipRenderController;

	var mRedeemRewardsButton:UIButton;

	var mAcceptButton:UIButton;

	var mExitButton:UIButton;

	var mReplayButton:UIButton;

	var mCrewButton:UIButton;

	var mBoxArray:Array<ASAny>;

	var mRewardArray:Array<ASAny>;

	var mDisplayOffers:Vector<GMOffer>;

	var mBoxPicked:Int = 0;

	var mRewardInfo:Array<ASAny>;

	var mCountGold:Int = 0;

	var mCountCrew:Int = 0;

	var mRewardIcon0:MovieClip;

	var mRewardIcon1:MovieClip;

	var mRewardIcon2:MovieClip;

	var mBox0:MovieClip;

	var mBox1:MovieClip;

	var mBox2:MovieClip;

	var mBoxButton0:UIButton;

	var mBoxButton1:UIButton;

	var mBoxButton2:UIButton;

	var mTimerTarget:Float = Math.NaN;

	var mCountdownTimer:Timer;

	var mTimerTargetDate:Date;

	var mRewardName:String;

	var mPaytoReplay:Bool = false;

	var mNoRoomInStorageForReward:Bool = false;

	var mSkipGoldCount:Bool = false;

	var mForceOpen:Bool = false;

	var mWindowGoldDisplayed:Bool = false;

	var mWindowMysteryDisplayed:Bool = false;

	var mGoldStartY:Int = 200;

	var mGoldEndY:Int = 0;

	var mGoldCount:Int = 0;

	var mGoldSlideTimer:Timer;

	var mGoldCountTimer:Timer;

	var mGoldCountTotal:Int = 0;

	var mGoldPerCrew:Int = 0;

	var mGoldPerCount:Int = 0;

	var mGoldDarkTimer:Timer;

	var mMysteryStartY:Int = 500;

	var mMysteryEndY:Int = 0;

	var mMysterySlideTimer:Timer;

	var mMysteryFadeTimer:Timer;

	var mBoxAlpha:Float = Math.NaN;

	var mRewardAlpha:Float = Math.NaN;

	var mSoundGoldPlunk:SoundAsset;

	var mSoundGoldStart:SoundAsset;

	var mSoundBox:SoundAsset;

	var mSoundComponent:DBSoundComponent;

	var mTimeToNext:Int = 0;

	var mCostPlay:Int = 0;

	public function new(dbFacade:DBFacade, closeCallback:ASFunction, forceOpen:Bool) {
		mForceOpen = forceOpen;
		super(dbFacade, "", "", null, true, true, function() {
			if (closeCallback != null) {
				closeCallback();
			}
		}, false);
		mDBFacade = dbFacade;
		mCloseCallback = closeCallback;
		mPopup.visible = false;
		mSoundComponent = new DBSoundComponent(mDBFacade);
		mAssetLoadingComponent.getSoundAsset(DBFacade.buildFullDownloadPath(DBGlobal.SFX_PATH), "ExpCollectSound", function(param1:SoundAsset) {
			mSoundGoldPlunk = param1;
		});
		mAssetLoadingComponent.getSoundAsset(DBFacade.buildFullDownloadPath(DBGlobal.SFX_PATH), "TEMP_DooberGoldLarge1", function(param1:SoundAsset) {
			mSoundGoldStart = param1;
		});
		mAssetLoadingComponent.getSoundAsset(DBFacade.buildFullDownloadPath(DBGlobal.SFX_PATH), "DailyRewardShred", function(param1:SoundAsset) {
			mSoundBox = param1;
		});
		mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/UI/db_UI_daily_reward.swf"), dailyRewardPopupLoaded);
	}

	function displayWindow() {
		if (mWindowGoldDisplayed == false) {
			mRoot.addChild(mDailyRewardGoldPopup);
			mGoldEndY = ASCompat.floatToInt(mDailyRewardGoldPopup.y + 40);
			mDailyRewardGoldPopup.y = mGoldStartY;
			mWindowGoldDisplayed = true;
			mGoldSlideTimer = Timers.create(16, 0, "UIDailyRewards.mGoldSlideTimer");
			EventListeners.add(mGoldSlideTimer, "timer", goldSlideTimerTick);
			mDailyRewardGoldPopup.alpha = 0;
			mGoldSlideTimer.start();
			mDBFacade.mInDailyReward = true;
		}
	}

	function goldSlideTimerTick(event:TimerEvent) {
		mDailyRewardGoldPopup.y -= 5 + 0.1 * Math.abs(mDailyRewardGoldPopup.y - mGoldEndY);
		mDailyRewardGoldPopup.alpha += 0.1;
		if (mDailyRewardGoldPopup.y <= mGoldEndY) {
			mDailyRewardGoldPopup.alpha = 1;
			mDailyRewardGoldPopup.y = mGoldEndY;
			EventListeners.remove(mGoldSlideTimer, "timer", goldSlideTimerTick);
			mGoldSlideTimer.stop();
			startGoldCount();
		}
	}

	function startGoldCount() {
		mCountGold = 0;
		mCountCrew = 0;
		var _loc1_ = ASCompat.floatToInt(10 / ASCompat.toNumber(mRewardInfo[1]) + 2);
		mGoldCountTimer = Timers.create(50, 0, "UIDailyRewards.mGoldCountTimer");
		EventListeners.add(mGoldCountTimer, "timer", goldCountTimerTick);
		mGoldCountTotal = ASCompat.floatToInt(ASCompat.toNumber(ASCompat.dynGetIndex(mRewardInfo[2],
			ASCompat.toNumber(mRewardInfo[0]) - 1)) * ASCompat.toNumber(mRewardInfo[1]));
		mGoldPerCount = ASCompat.floatToInt(5 + 0.5 * (mGoldCountTotal / 30));
		mGoldPerCrew = ASCompat.toInt(ASCompat.dynGetIndex(mRewardInfo[2], ASCompat.toNumber(mRewardInfo[0]) - 1));
		if (mSkipGoldCount) {
			startMysterySlide();
		} else {
			mGoldCountTimer.start();
		}
		if (mSoundGoldStart != null) {
			mSoundComponent.playSfxOneShot(mSoundGoldStart);
		}
	}

	function goldCountTimerTick(event:TimerEvent) {
		var _loc2_:GlowFilter = null;
		if (mDBFacade == null) {
			EventListeners.remove(mGoldCountTimer, "timer", goldCountTimerTick);
			mGoldCountTimer.stop();
			return;
		}
		mCountGold += mGoldPerCount;
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number, "text", Std.string(mCountGold));
		if (mCountGold >= mGoldPerCrew * (mCountCrew + 1) && mCountCrew < ASCompat.toNumber(mRewardInfo[1]) - 1) {
			if (mSoundGoldPlunk != null) {
				mSoundComponent.playSfxOneShot(mSoundGoldPlunk);
			}
			if (mSoundGoldStart != null) {
				mSoundComponent.playSfxOneShot(mSoundGoldStart);
			}
			mCountCrew += 1;
			TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.header_crew_bonus_number, flash.text.TextField),
				Std.string(mCountCrew), 0.73);
			_loc2_ = new GlowFilter((16777215 : UInt), 1, 5, 5, 1, 1, false, false);
			_loc2_.quality = 2;
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number, "filters", [_loc2_]);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.header_crew_bonus_number, "filters", [_loc2_]);
			mGoldDarkTimer = Timers.create(100, 0, "UIDailyRewards.mGoldDarkTimer");
			EventListeners.add(mGoldDarkTimer, "timer", darkenGoldText);
			mGoldDarkTimer.start();
		}
		if (mCountGold >= mGoldCountTotal) {
			TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_number, flash.text.TextField), Std.string(mGoldCountTotal));
			TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.header_crew_bonus_number, flash.text.TextField),
				Std.string(ASCompat.toNumber(mRewardInfo[1]) - 1), 0.73);
			EventListeners.remove(mGoldCountTimer, "timer", goldCountTimerTick);
			mGoldCountTimer.stop();
			startMysterySlide();
		}
	}

	function darkenGoldText(event:TimerEvent) {
		if (mDBFacade == null) {
			return;
		}
		var _loc2_ = new GlowFilter((0 : UInt), 1, 2, 2, 4, 1, false, false);
		_loc2_.quality = 2;
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number, "filters", [_loc2_]);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.header_crew_bonus_number, "filters", [_loc2_]);
		EventListeners.remove(mGoldDarkTimer, "timer", goldCountTimerTick);
		mGoldDarkTimer.stop();
	}

	function startMysterySlide() {
		if (mWindowMysteryDisplayed == false) {
			mRoot.addChild(mDailyRewardMysteryBoxPopup);
			mWindowMysteryDisplayed = true;
		}
		mMysteryEndY = ASCompat.floatToInt(mDailyRewardMysteryBoxPopup.y + 40);
		mDailyRewardMysteryBoxPopup.y = mMysteryStartY;
		mMysterySlideTimer = Timers.create(16, 0, "UIDailyRewards.mMysterySlideTimer");
		EventListeners.add(mMysterySlideTimer, "timer", mysterySlideTimerTick);
		mDailyRewardMysteryBoxPopup.alpha = 0;
		mMysterySlideTimer.start();
	}

	function mysterySlideTimerTick(event:TimerEvent) {
		mDailyRewardMysteryBoxPopup.alpha += 0.1;
		mDailyRewardMysteryBoxPopup.y -= 5 + 0.1 * Math.abs(mDailyRewardMysteryBoxPopup.y - mMysteryEndY);
		if (mDailyRewardMysteryBoxPopup.y <= mMysteryEndY) {
			mDailyRewardMysteryBoxPopup.y = mMysteryEndY;
			EventListeners.remove(mMysterySlideTimer, "timer", mysterySlideTimerTick);
			mMysterySlideTimer.stop();
			mDailyRewardMysteryBoxPopup.alpha = 1;
		}
	}

	function startBoxFade() {
		mMysteryFadeTimer = Timers.create(16, 0, "UIDailyRewards.mMysteryFadeTimer");
		mBoxAlpha = 1;
		mRewardAlpha = 0;
		EventListeners.add(mMysteryFadeTimer, "timer", mysteryFadeTimerTick);
		mMysteryFadeTimer.start();
	}

	function mysteryFadeTimerTick(event:TimerEvent) {
		var _loc2_ = 0;
		if (mBoxAlpha > 0) {
			mBoxAlpha = Math.max(mBoxAlpha - 0.15, 0);
			_loc2_ = 0;
			while (_loc2_ < 3) {
				if (mBoxPicked == _loc2_) {
					ASCompat.setProperty(mBoxArray[_loc2_], "alpha", mBoxAlpha);
				} else {
					ASCompat.setProperty(mBoxArray[_loc2_], "alpha", mBoxAlpha);
					ASCompat.setProperty(mRewardArray[_loc2_], "alpha", mRewardAlpha);
				}
				_loc2_++;
			}
		} else if (mRewardAlpha < 1) {
			mRewardAlpha = Math.min(mRewardAlpha + 0.15, 1);
			_loc2_ = 0;
			while (_loc2_ < 3) {
				if (mBoxPicked == _loc2_) {
					ASCompat.setProperty(mBoxArray[_loc2_], "alpha", mBoxAlpha);
				} else {
					ASCompat.setProperty(mBoxArray[_loc2_], "alpha", mBoxAlpha);
					ASCompat.setProperty(mRewardArray[_loc2_], "alpha", mRewardAlpha);
				}
				_loc2_++;
			}
		} else {
			EventListeners.remove(mMysteryFadeTimer, "timer", mysteryFadeTimerTick);
			mMysteryFadeTimer.stop();
			ASCompat.setProperty(mBoxArray[0], "visible", false);
			ASCompat.setProperty(mBoxArray[1], "visible", false);
			ASCompat.setProperty(mBoxArray[2], "visible", false);
			startTimer(mTimeToNext);
		}
	}

	function dailyRewardPopupLoaded(swfAsset:SwfAsset) {
		var popupGoldClass:Dynamic;
		var popupMysteryBoxClass:Dynamic;
		var slotMovieClass:Dynamic;
		var crewTooltip:MovieClip;
		if (mDBFacade == null) {
			return;
		}
		popupGoldClass = swfAsset.getClass("UI_daily_rewards");
		popupMysteryBoxClass = swfAsset.getClass("UI_daily_rewards_mysterybox");
		slotMovieClass = swfAsset.getClass("reveal_storageBox_slotMachine");
		mDailyRewardGoldPopup = ASCompat.coerce(ASCompat.createInstance(popupGoldClass, []), flash.display.MovieClip);
		mDailyRewardMysteryBoxPopup = ASCompat.coerce(ASCompat.createInstance(popupMysteryBoxClass, []), flash.display.MovieClip);
		mSlotMovie = ASCompat.coerce(ASCompat.createInstance(slotMovieClass, []), flash.display.MovieClip);
		mCrewBonusController = new MovieClipRenderController(mDBFacade,
			ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim, flash.display.MovieClip));
		mCrewBonusController.loop = false;
		mCrewBonusController.stop();
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).crewBonus_anim, "visible", false);
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).title_label, flash.text.TextField), "DAILY_REWARDS_POPUP_TITLE");
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_message1, flash.text.TextField), "DAILY_REWARDS_WELCOME");
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).checkbox01.label_day, flash.text.TextField), "DAILY_REWARDS_DAY1");
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).checkbox02.label_day, flash.text.TextField), "DAILY_REWARDS_DAY2");
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).checkbox03.label_day, flash.text.TextField), "DAILY_REWARDS_DAY3");
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.header_crew_bonus_number, "text", "");
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.tooltip.title_label, flash.text.TextField),
			"TEAM_BONUS_TOOLTIP_TITLE");
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.tooltip.description_label, flash.text.TextField),
			"TEAM_BONUS_TOOLTIP_DESCRIPTION");
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).inv_empty_slot01.coin, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).inv_empty_slot02.coin, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).inv_empty_slot03.coin, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox01.selected, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox02.selected, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox03.selected, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number01, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number02, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number03, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number, "visible", false);
		mDailyRewardGoldPopup.scaleX = mDailyRewardGoldPopup.scaleY = DBGlobal.UI_16_TO_9_PORT_OBJECT_SCALE;
		mDailyRewardGoldPopup.x = 250;
		mDailyRewardMysteryBoxPopup.scaleX = mDailyRewardMysteryBoxPopup.scaleY = DBGlobal.UI_16_TO_9_PORT_OBJECT_SCALE;
		mDailyRewardMysteryBoxPopup.x = 962;
		mDailyRewardMysteryBoxPopup.y = mDailyRewardGoldPopup.height + 26;
		Locale.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).button_accept.label, flash.text.TextField), "DAILY_REWARDS_ACCEPT");
		Locale.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).button_replay.label, flash.text.TextField), "DAILY_REWARDS_REPLAY");
		Locale.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message2, flash.text.TextField), "DAILY_REWARDS_SELECT");
		Locale.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message3, flash.text.TextField), "DAILY_REWARDS_COMEBACK", null, 1.55);
		TextUtil.fitToField(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message3, flash.text.TextField));
		TextUtil.fitToField(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_remaining, flash.text.TextField));
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.plus, flash.text.TextField), "DAILY_REWARDS_WITH");
		Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_dailybonus, flash.text.TextField), "DAILY_REWARDS_BONUS");
		mAcceptButton = new UIButton(mDBFacade, ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).button_accept, flash.display.MovieClip));
		mReplayButton = new UIButton(mDBFacade, ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).button_replay, flash.display.MovieClip));
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).button_replay.l_numberabel, "text", "");
		mExitButton = new UIButton(mDBFacade, ASCompat.coerce((mDailyRewardGoldPopup : ASAny).close, flash.display.MovieClip));
		mExitButton.releaseCallback = function() {
			exitButtonPushed();
		};
		crewTooltip = ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.tooltip, flash.display.MovieClip);
		if (crewTooltip != null && crewTooltip.width < 300) {
			crewTooltip.scaleX = crewTooltip.scaleY = DBGlobal.UI_16_TO_9_PORT_OBJECT_SCALE;
		}
		mCrewButton = new UIButton(mDBFacade, ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus, flash.display.MovieClip));
		mReplayButton.isToTheLeftOf(mAcceptButton);
		mReplayButton.upNavigation = mExitButton;
		mAcceptButton.upNavigation = mExitButton;
		mSlotMovieController = new MovieClipRenderController(mDBFacade, mSlotMovie);
		mAcceptButton.visible = false;
		mReplayButton.visible = false;
		mPaytoReplay = false;
		stopTimer();
		askAboutDailyReward();
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).arrow01, "visible", false);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).arrow02, "visible", false);
	}

	function mouseOverCrewListener(e:Event) {
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.tooltip, "visible", true);
	}

	function mouseOutCrewListener(e:Event) {
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.tooltip, "visible", false);
	}

	function stopTimer() {
		if (mDailyRewardMysteryBoxPopup == null) {
			return;
		}
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_timer, "visible", false);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_remaining, "visible", false);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_message3, "visible", false);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).timer_clock, "visible", false);
		if (mCountdownTimer != null) {
			EventListeners.remove(mCountdownTimer, "timer", timerTick);
			mCountdownTimer.stop();
			mCountdownTimer = null;
		}
	}

	function getNextDay():Date {
		var _loc1_ = GameClock.getWebServerDate();
		ASCompat.ASDate.setTime(_loc1_,
			ASCompat.ASDate.getTime(_loc1_) + 86400000 - (_loc1_.getSeconds() * 1000 + _loc1_.getMinutes() * 60000 + _loc1_.getHours() * 3600000));
		return _loc1_;
	}

	function startTimer(secondsToGo:Int) {
		var now:Date;
		if (mCountdownTimer != null) {
			return;
		}
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_timer, "visible", true);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_remaining, "visible", true);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_message3, "visible", true);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).timer_clock, "visible", true);
		now = GameClock.getWebServerDate();
		mTimerTargetDate = GameClock.getWebServerDate();
		ASCompat.ASDate.setTime(mTimerTargetDate, ASCompat.ASDate.getTime(mTimerTargetDate) + 1000 * secondsToGo);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_timer, "text", "");
		mCountdownTimer = Timers.create(1000, 0, "UIDailyRewards.mCountdownTimer");
		EventListeners.add(mCountdownTimer, "timer", timerTick);
		mCountdownTimer.start();
		mAcceptButton.visible = true;
		mReplayButton.visible = true;
		mBoxButton0.enabled = false;
		mBoxButton1.enabled = false;
		mBoxButton2.enabled = false;
		mAcceptButton.releaseCallback = function() {
			exitButtonPushed();
		};
		mReplayButton.releaseCallback = function() {
			playAgain();
		};
	}

	function playAgain() {
		var _loc1_:UICashPage = null;
		if (mDBFacade.dbAccountInfo.premiumCurrency < (mCostPlay:UInt)) {
			mDBFacade.metrics.log("ShopCashPagePresented");
			_loc1_ = new UICashPage(mDBFacade);
		} else {
			mDBFacade.metrics.log("DailyRewardsHitReplay");
			resetMysteryBox(true);
		}
	}

	function timerTick(event:TimerEvent) {
		var _loc6_ = GameClock.getWebServerDate();
		var _loc7_ = Date.now();
		var _loc2_ = Date.now();
		ASCompat.ASDate.setTime(_loc2_, 3600000 * 8);
		ASCompat.ASDate.setTime(_loc7_, ASCompat.ASDate.getTime(_loc2_) + ASCompat.ASDate.getTime(mTimerTargetDate) - ASCompat.ASDate.getTime(_loc6_));
		var _loc3_ = ASCompat.floatToInt(mTimerTargetDate.getSeconds() - _loc6_.getSeconds());
		var _loc5_ = ASCompat.floatToInt(mTimerTargetDate.getMinutes() - _loc6_.getMinutes());
		var _loc4_ = ASCompat.floatToInt(mTimerTargetDate.getHours() - _loc6_.getHours());
		TextUtil.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_timer, flash.text.TextField),
			Std.string(_loc7_.getHours())
			+ ":"
			+ zeroPad(ASCompat.floatToInt(_loc7_.getMinutes()), 2)
			+ ":"
			+ zeroPad(ASCompat.floatToInt(_loc7_.getSeconds()), 2));
		if (ASCompat.ASDate.getTime(mTimerTargetDate) <= ASCompat.ASDate.getTime(_loc6_)) {
			resetMysteryBox();
			askAboutDailyReward();
		}
	}

	public function zeroPad(number:Int, width:Int):String {
		var _loc3_ = "" + number;
		while (_loc3_.length < width) {
			_loc3_ = "0" + _loc3_;
		}
		return _loc3_;
	}

	public function resetMysteryBox(paytoPlay:Bool = false) {
		stopTimer();
		mAcceptButton.visible = false;
		mReplayButton.visible = false;
		mPaytoReplay = paytoPlay;
		mBoxButton0.enabled = true;
		mBoxButton1.enabled = true;
		mBoxButton2.enabled = true;
		if (mRewardIcon0 != null) {
			(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box01.removeChild(mRewardIcon0);
			(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box02.removeChild(mRewardIcon1);
			(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box03.removeChild(mRewardIcon2);
		}
		mBox0.visible = true;
		mBox0.alpha = 1;
		mBoxButton0.root.filters = null;
		mBox1.visible = true;
		mBox1.alpha = 1;
		mBoxButton1.root.filters = null;
		mBox2.visible = true;
		mBox2.alpha = 1;
		mBoxButton2.root.filters = null;
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).label_message3, "visible", false);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).timer_clock, "visible", false);
		Locale.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message2, flash.text.TextField), "DAILY_REWARDS_SELECT");
		mRewardIcon0 = null;
		mRewardIcon1 = null;
		mRewardIcon2 = null;
		mDBFacade.menuNavigationController.setFocusedUiObject(mBoxButton0);
		hilightButton(mBoxButton0);
	}

	function exitButtonPushed() {
		mDBFacade.menuNavigationController.popLayer("DAILY_LOGIN_POPUP");
		mDBFacade.metrics.log("DailyRewardCancel");
		if (mCountdownTimer == null) {
			mDBFacade.metrics.log("DailyRewardsExitedWithoutRedeeming");
		}
		destroy();
	}

	override public function destroy() {
		stopTimer();
		if (mMysterySlideTimer != null) {
			mMysterySlideTimer.stop();
		}
		if (mCountdownTimer != null) {
			mCountdownTimer.stop();
		}
		if (mGoldSlideTimer != null) {
			mGoldSlideTimer.stop();
		}
		if (mGoldCountTimer != null) {
			mGoldCountTimer.stop();
		}
		if (mGoldDarkTimer != null) {
			mGoldDarkTimer.stop();
		}
		if (mMysteryFadeTimer != null) {
			mMysteryFadeTimer.stop();
		}
		if (mWindowGoldDisplayed == true) {
			if (mRoot != null && mDailyRewardGoldPopup != null) {
				mRoot.removeChild(mDailyRewardGoldPopup);
			}
		}
		if (mWindowMysteryDisplayed == true) {
			if (mRoot != null && mDailyRewardMysteryBoxPopup != null) {
				mRoot.removeChild(mDailyRewardMysteryBoxPopup);
			}
		}
		mDailyRewardGoldPopup = null;
		mDailyRewardMysteryBoxPopup = null;
		mTownRoot = null;
		if (mCloseButton != null) {
			mCloseButton.destroy();
		}
		mCloseButton = null;
		if (mCloseCallback != null) {
			mCloseCallback();
		}
		mCloseCallback = null;
		if (mSoundComponent != null) {
			mSoundComponent.destroy();
			mSoundComponent = null;
		}
		mDBFacade.mInDailyReward = false;
		super.destroy();
		mDBFacade = null;
	}

	public function askAboutDailyReward() {
		var requestFunc = JSONRPCService.getFunction("AskAboutDailyReward", mDBFacade.rpcRoot + "store");
		requestFunc(mDBFacade.dbAccountInfo.id, mDBFacade.validationToken, mDBFacade.demographics, function(param1:Array<ASAny>) {
			mRewardInfo = param1;
			if (ASCompat.toNumber(mRewardInfo[3]) > 0 && mForceOpen == false) {
				Logger.info("UIDailyRewards: Already Redeemed Closings Daily Reward Info: " + param1);
				destroy();
			} else {
				Logger.info("UIDailyRewards: success - got Daily Reward Info: " + param1);
				mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/Icons/Items/db_icons_items.swf"), coinsLoaded);
			}
		}, function(param1:Error) {
			Logger.info("UIDailyRewards: asking about daily rewards: ERROR:" + Std.string(param1));
		});
	}

	function coinsLoaded(swfAsset:SwfAsset) {
		var mysteryBoxClass:Dynamic;
		var smallCoinClass:Dynamic;
		var mediumCoinClass:Dynamic;
		var largeCoinClass:Dynamic;
		if (mDBFacade == null) {
			return;
		}
		mysteryBoxClass = swfAsset.getClass("db_items_box_mystery");
		mBox0 = ASCompat.coerce(ASCompat.createInstance(mysteryBoxClass, []), flash.display.MovieClip);
		mBox1 = ASCompat.coerce(ASCompat.createInstance(mysteryBoxClass, []), flash.display.MovieClip);
		mBox2 = ASCompat.coerce(ASCompat.createInstance(mysteryBoxClass, []), flash.display.MovieClip);
		mBoxButton0 = new UIButton(mDBFacade, mBox0);
		mBoxButton1 = new UIButton(mDBFacade, mBox1);
		mBoxButton2 = new UIButton(mDBFacade, mBox2);
		mBoxButton0.releaseCallback = function() {
			requestDailyRewards(0);
		};
		mBoxButton1.releaseCallback = function() {
			requestDailyRewards(1);
		};
		mBoxButton2.releaseCallback = function() {
			requestDailyRewards(2);
		};
		mBoxButton0.rollOverCallback = function() {
			hilightButton(mBoxButton0);
		};
		mBoxButton1.rollOverCallback = function() {
			hilightButton(mBoxButton1);
		};
		mBoxButton2.rollOverCallback = function() {
			hilightButton(mBoxButton2);
		};
		mBoxButton0.rollOutCallback = function() {
			unhilightButton(mBoxButton0);
		};
		mBoxButton1.rollOutCallback = function() {
			unhilightButton(mBoxButton1);
		};
		mBoxButton2.rollOutCallback = function() {
			unhilightButton(mBoxButton2);
		};
		mBoxButton0.navigationSelectedInteraction = function() {
			hilightButton(mBoxButton0);
		};
		mBoxButton1.navigationSelectedInteraction = function() {
			hilightButton(mBoxButton1);
		};
		mBoxButton2.navigationSelectedInteraction = function() {
			hilightButton(mBoxButton2);
		};
		mBoxButton0.navigationSetToUnselectedInteraction = function() {
			unhilightButton(mBoxButton0);
		};
		mBoxButton1.navigationSetToUnselectedInteraction = function() {
			unhilightButton(mBoxButton1);
		};
		mBoxButton2.navigationSetToUnselectedInteraction = function() {
			unhilightButton(mBoxButton2);
		};
		mBoxButton0.enabled = true;
		mBoxButton1.enabled = true;
		mBoxButton2.enabled = true;
		mDBFacade.menuNavigationController.pushNewLayer("DAILY_LOGIN_POPUP", exitButtonPushed, mExitButton, mExitButton);
		mBoxButton0.isToTheLeftOf(mBoxButton1);
		mBoxButton1.isToTheLeftOf(mBoxButton2);
		mBoxButton0.downNavigation = mReplayButton;
		mBoxButton0.upNavigation = mExitButton;
		mBoxButton1.upNavigation = mExitButton;
		mBoxButton2.upNavigation = mExitButton;
		mExitButton.downNavigation = mBoxButton0;
		mDBFacade.menuNavigationController.setFocusedUiObject(mBoxButton0);
		hilightButton(mBoxButton0);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box01.storage_box, "visible", false);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box02.storage_box, "visible", false);
		ASCompat.setProperty((mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box03.storage_box, "visible", false);
		(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box01.addChild(mBox0);
		(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box02.addChild(mBox1);
		(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box03.addChild(mBox2);
		mBoxArray = [mBox0, mBox1, mBox2];
		smallCoinClass = swfAsset.getClass("db_items_gems_small");
		mediumCoinClass = swfAsset.getClass("db_items_gems_medium_static");
		largeCoinClass = swfAsset.getClass("db_items_gems_large_static");
		if (ASCompat.toNumber(mRewardInfo[0]) == 1) {
			smallCoinClass = swfAsset.getClass("db_items_gems_small_anim");
		} else if (ASCompat.toNumber(mRewardInfo[0]) == 2) {
			mediumCoinClass = swfAsset.getClass("db_items_gems_medium");
		} else if (ASCompat.toNumber(mRewardInfo[0]) == 3) {
			largeCoinClass = swfAsset.getClass("db_items_gems_large");
		}
		setRewardAmounts(ASCompat.toInt(mRewardInfo[0]), ASCompat.toInt(mRewardInfo[1]), ASCompat.coerce(mRewardInfo[2], Array),
			ASCompat.toInt(mRewardInfo[3]), ASCompat.toInt(mRewardInfo[4]), smallCoinClass, mediumCoinClass, largeCoinClass);
	}

	function hilightButton(buttonToHilight:UIButton) {
		var _loc2_ = new GlowFilter((16763972 : UInt), 1, 7, 7, 3, 1, false, false);
		_loc2_.quality = 2;
		buttonToHilight.root.filters = cast([_loc2_]);
	}

	function unhilightButton(buttonToHilight:UIButton) {
		var _loc2_ = new GlowFilter((0 : UInt), 0, 5, 5, 1, 1, false, false);
		_loc2_.quality = 2;
		buttonToHilight.root.filters = null;
	}

	function setRewardAmounts(concurrentDays:Int, numHeros:Int, baseValue:Array<ASAny>, secondsUntilNextReward:Int, costPlay:Int, smallCoinClass:Dynamic,
			mediumCoinClass:Dynamic, largeCoinClass:Dynamic) {
		var _loc9_:Array<ASAny> = null;
		displayWindow();
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number01, "visible", true);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number02, "visible", true);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number03, "visible", true);
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).label_number, "visible", true);
		TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_number01, flash.text.TextField), ASCompat.toString(baseValue[0]));
		TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_number02, flash.text.TextField), ASCompat.toString(baseValue[1]));
		TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_number03, flash.text.TextField), ASCompat.toString(baseValue[2]));
		mCostPlay = costPlay;
		TextUtil.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).button_replay.l_numberabel, flash.text.TextField), Std.string(costPlay));
		if (secondsUntilNextReward > 0 && 1 != 0) {
			mSkipGoldCount = true;
			TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_number, flash.text.TextField),
				Std.string(ASCompat.toNumber(baseValue[concurrentDays - 1]) * numHeros));
			TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.header_crew_bonus_number, flash.text.TextField),
				Std.string((numHeros - 1)), 0.73);
		} else {
			TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_number, flash.text.TextField), "0");
			TextUtil.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).crewBonus_anim.crewBonus.header_crew_bonus_number, flash.text.TextField), "0",
				0.73);
		}
		ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).crewBonus_anim, "visible", true);
		mCrewBonusController.play();
		var _loc14_ = ASCompat.coerce(ASCompat.createInstance(smallCoinClass, []), flash.display.MovieClip);
		var _loc15_ = ASCompat.coerce(ASCompat.createInstance(mediumCoinClass, []), flash.display.MovieClip);
		var _loc16_ = ASCompat.coerce(ASCompat.createInstance(largeCoinClass, []), flash.display.MovieClip);
		var _loc12_ = new MovieClipRenderController(mDBFacade, _loc14_);
		var _loc10_ = new MovieClipRenderController(mDBFacade, _loc15_);
		var _loc11_ = new MovieClipRenderController(mDBFacade, _loc16_);
		_loc12_.loop = true;
		_loc10_.loop = true;
		_loc11_.loop = true;
		_loc12_.play((0 : UInt), true);
		_loc10_.play((0 : UInt), true);
		_loc11_.play((0 : UInt), true);
		var _loc13_ = new GlowFilter((16777215 : UInt), 1, 25, 25, 1, 1, false, false);
		_loc13_.quality = 2;
		(mDailyRewardGoldPopup : ASAny).inv_empty_slot01.addChild(_loc14_);
		(mDailyRewardGoldPopup : ASAny).inv_empty_slot02.addChild(_loc15_);
		(mDailyRewardGoldPopup : ASAny).inv_empty_slot03.addChild(_loc16_);
		if (concurrentDays == 1) {
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox01.selected, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).inv_empty_slot01, "filters", [_loc13_]);
			_loc15_.scaleX = 0.75;
			_loc15_.scaleY = 0.75;
			_loc16_.scaleX = 0.75;
			_loc16_.scaleY = 0.75;
		} else if (concurrentDays == 2) {
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox01.selected, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox02.selected, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).arrow01, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).inv_empty_slot02, "filters", [_loc13_]);
			_loc14_.scaleX = 0.75;
			_loc14_.scaleY = 0.75;
			_loc16_.scaleX = 0.75;
			_loc16_.scaleY = 0.75;
		} else if (concurrentDays == 3) {
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox01.selected, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox02.selected, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).checkbox03.selected, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).arrow01, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).arrow02, "visible", true);
			ASCompat.setProperty((mDailyRewardGoldPopup : ASAny).inv_empty_slot03, "filters", [_loc13_]);
			_loc14_.scaleX = 0.75;
			_loc14_.scaleY = 0.75;
			_loc15_.scaleX = 0.75;
			_loc15_.scaleY = 0.75;
		}
		if (secondsUntilNextReward > 0) {
			_loc9_ = [0, 0, 0];
			displayRewards(0, _loc9_, secondsUntilNextReward, false);
		}
	}

	function requestDailyRewards(boxPicked:Int) {
		var requestFunc:ASFunction;
		var paidReplay:Bool;
		mBoxButton0.enabled = false;
		mBoxButton1.enabled = false;
		mBoxButton2.enabled = false;
		requestFunc = JSONRPCService.getFunction("RequestRedeemDailyRewards", mDBFacade.rpcRoot + "store");
		paidReplay = mPaytoReplay;
		requestFunc(mDBFacade.dbAccountInfo.id, mDBFacade.validationToken, boxPicked, mPaytoReplay, mDBFacade.demographics, function(param1:Array<ASAny>) {
			var _loc2_:Array<ASAny> = null;
			Logger.info("UIDailyRewards: success - Redeemed Daily Reward: " + param1 + " Picked:" + boxPicked);
			if (ASCompat.toNumber(param1[0]) == 0 && ASCompat.toNumber(param1[1]) == 0) {
				_loc2_ = [0, 0, 0];
				displayRewards(boxPicked, _loc2_, ASCompat.toInt(param1[2]), false);
			} else {
				displayRewards(boxPicked, ASCompat.coerce(param1[0], Array), ASCompat.toInt(param1[2]), ASCompat.toBool(param1[3]));
				if (paidReplay && mDBFacade != null) {
					mDBFacade.steamAchievementsHelper.addValueToStatInt(1, "DAILY_REWARDS_REROLLED");
					mDBFacade.steamAchievementsHelper.unlockAchievement("REROLL_DAILY_REWARD");
				}
				if (mDBFacade != null) {
					mDBFacade.dbAccountInfo.parseResponse(param1[1]);
				}
			}
		}, function(param1:Error) {
			Logger.info("UIDailyRewards: Redeemed daily rewards: ERROR:" + Std.string(param1));
		});
		mPaytoReplay = false;
	}

	function displayRewards(boxPicked:Int, rewards:Array<ASAny>, timeToNext:Int, gotRefund:Bool) {
		var offer0:GMOffer;
		var offer1:GMOffer;
		var offer2:GMOffer;
		if (mDBFacade == null) {
			return;
		}
		mBoxPicked = boxPicked;
		mNoRoomInStorageForReward = gotRefund;
		mDisplayOffers = new Vector<GMOffer>();
		if (ASCompat.toNumber(rewards[0]) == 0) {
			Locale.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message2, flash.text.TextField), "DAILY_REWARDS_ALREADY");
			Locale.setText(ASCompat.coerce((mDailyRewardGoldPopup : ASAny).label_message1, flash.text.TextField), "DAILY_REWARDS_ALREADY_GOLD");
			startTimer(timeToNext);
			return;
		}
		while (rewards.length > 0) {
			mDisplayOffers.push(ASCompat.coerce(mDBFacade.gameMaster.offerById.itemFor(rewards.pop()), gameMasterDictionary.GMOffer));
		}
		ASCompat.ASVector.reverse(mDisplayOffers);
		if (mDisplayOffers.length == 3) {
			mSlotMovieController.loop = false;
			mSlotMovie.play();
			mSlotMovieController.playRate = 2.65;
			mSlotMovieController.play((0 : UInt));
			mSlotMovie.visible = true;
			if (mSoundBox != null) {
				mSoundComponent.playSfxOneShot(mSoundBox);
			}
			offer0 = mDisplayOffers[0];
			offer1 = mDisplayOffers[1];
			offer2 = mDisplayOffers[2];
			if (offer0.BundleSwfFilepath != "" && offer0.BundleIcon != "") {
				mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(offer0.BundleSwfFilepath), function(param1:SwfAsset) {
					var rewardController0:MovieClipRenderController;
					var swfAsset = param1;
					var rewardIconClass0 = swfAsset.getClass(offer0.BundleIcon);
					mRewardIcon0 = ASCompat.coerce(ASCompat.createInstance(rewardIconClass0, []), flash.display.MovieClip);
					(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box01.addChild(mRewardIcon0);
					rewardController0 = new MovieClipRenderController(mDBFacade, mRewardIcon0);
					rewardController0.play((0 : UInt), true);
					if (boxPicked == 0) {
						mBox0.visible = false;
						(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box01.addChild(mSlotMovie);
						mSlotMovieController.finishedCallback = function() {
							finalRewardReveal(0, timeToNext);
						};
						mRewardName = offer0.BundleName;
						mRewardIcon0.visible = false;
					} else {
						mRewardIcon0.alpha = 0;
					}
				});
			}
			if (offer1.BundleSwfFilepath != "" && offer1.BundleIcon != "") {
				mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(offer1.BundleSwfFilepath), function(param1:SwfAsset) {
					var rewardController1:MovieClipRenderController;
					var swfAsset = param1;
					var rewardIconClass1 = swfAsset.getClass(offer1.BundleIcon);
					mRewardIcon1 = ASCompat.coerce(ASCompat.createInstance(rewardIconClass1, []), flash.display.MovieClip);
					(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box02.addChild(mRewardIcon1);
					rewardController1 = new MovieClipRenderController(mDBFacade, mRewardIcon1);
					rewardController1.play((0 : UInt), true);
					if (boxPicked == 1) {
						mBox1.visible = false;
						(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box02.addChild(mSlotMovie);
						mSlotMovieController.finishedCallback = function() {
							finalRewardReveal(1, timeToNext);
						};
						mRewardName = offer1.BundleName;
						mRewardIcon1.visible = false;
					} else {
						mRewardIcon1.alpha = 0;
					}
				});
			}
			if (offer2.BundleSwfFilepath != "" && offer2.BundleIcon != "") {
				mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(offer2.BundleSwfFilepath), function(param1:SwfAsset) {
					var rewardController2:MovieClipRenderController;
					var swfAsset = param1;
					var rewardIconClass2 = swfAsset.getClass(offer2.BundleIcon);
					mRewardIcon2 = ASCompat.coerce(ASCompat.createInstance(rewardIconClass2, []), flash.display.MovieClip);
					(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box03.addChild(mRewardIcon2);
					rewardController2 = new MovieClipRenderController(mDBFacade, mRewardIcon2);
					rewardController2.play((0 : UInt), true);
					if (boxPicked == 2) {
						mBox2.visible = false;
						(mDailyRewardMysteryBoxPopup : ASAny).inv_empty_slot_storage_box03.addChild(mSlotMovie);
						mSlotMovieController.finishedCallback = function() {
							finalRewardReveal(2, timeToNext);
						};
						mRewardName = offer2.BundleName;
						mRewardIcon2.visible = false;
					} else {
						mRewardIcon2.alpha = 0;
					}
				});
			}
			mRewardArray = [mRewardIcon0, mRewardIcon1, mRewardIcon2];
		}
		Locale.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message2, flash.text.TextField), "DAILY_REWARDS_YOU_GOT");
		mDBFacade.steamAchievementsHelper.unlockAchievement("COLLECT_DAILY_REWARD");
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

	function finalRewardReveal(rewardIndex:Int, timeToNext:Int) {
		var _loc3_ = 0;
		_loc3_ = 0;
		while (_loc3_ < 3) {
			if (rewardIndex != _loc3_) {
				desaturate(ASCompat.coerce(mRewardArray[_loc3_], flash.display.DisplayObject));
			}
			_loc3_++;
		}
		ASCompat.setProperty(mRewardArray[0], "visible", true);
		ASCompat.setProperty(mRewardArray[1], "visible", true);
		ASCompat.setProperty(mRewardArray[2], "visible", true);
		ASCompat.setProperty(mRewardArray[rewardIndex], "visible", true);
		mSlotMovie.visible = false;
		startBoxFade();
		if (mNoRoomInStorageForReward) {
			TextUtil.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message2, flash.text.TextField),
				Locale.getString("DAILY_REWARDS_YOU_GOT_REFUND") + mRewardName.toUpperCase() + Locale.getString("DAILY_REWARDS_STORAGE_FULL"));
		} else {
			TextUtil.setText(ASCompat.coerce((mDailyRewardMysteryBoxPopup : ASAny).label_message2, flash.text.TextField),
				Locale.getString("DAILY_REWARDS_YOU_GOT") + mRewardName.toUpperCase());
		}
		mTimeToNext = timeToNext;
	}
}
