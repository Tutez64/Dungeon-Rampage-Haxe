package uI.tavern;

import account.AvatarInfo;
import account.StoreServicesController;
import brain.assetRepository.AssetLoadingComponent;
import brain.clock.GameClock;
import brain.logger.Logger;
import brain.render.MovieClipRenderController;
import brain.uI.UIButton;
import brain.uI.UIObject;
import brain.uI.UIProgressBar;
import brain.utils.ColorMatrix;
import brain.utils.TextUtil;
import brain.workLoop.LogicalWorkComponent;
import collections.IMapIterator;
import collections.Map;
import dBGlobals.DBGlobal;
import facade.DBFacade;
import facade.GameMasterLocale;
import facade.Locale;
import gameMasterDictionary.GMHero;
import gameMasterDictionary.GMOffer;
import gameMasterDictionary.GMSkin;
import gameMasterDictionary.GMWeaponMastertype;
import town.TownHeader;
import uI.*;
import flash.display.MovieClip;
import flash.geom.Point;
import flash.text.TextField;

class UITavern {
	static inline final ONE_DAY_MS:Float = 86400000;

	static inline final ONE_HOUR_MS:Float = 3600000;

	var mRootMovieClip:MovieClip;

	var mDBFacade:DBFacade;

	var mHeroSlots:Vector<UIButton>;

	var mWeaponIconsVector:Vector<UIObject>;

	var mWeaponIcons3:Vector<UIObject>;

	var mWeaponIcons4:Vector<UIObject>;

	var mSkinVector:Vector<UITavernSkinButton>;

	var mAvatarSelectorStartIndex:Int = 0;

	var mSelectorRightScroll:UIButton;

	var mSelectorLeftScroll:UIButton;

	var mAssetLoadingComponent:AssetLoadingComponent;

	var mLogicalWorkComponent:LogicalWorkComponent;

	var mBuyButton:UIButton;

	var mBuyButtonCoin:UIButton;

	var mBuyButtonCash:UIButton;

	var mHeroRequiredForSkinPurchase:MovieClip;

	var mChosenAvatarID:UInt = 0;

	var mAvatarIdToMakeActiveAvatar:UInt = 0;

	var mCurrentChosenIndex:Int = 0;

	var mActiveAvatar:AvatarInfo;

	var mXPBar:UIProgressBar;

	var mXPText:TextField;

	var mXPLevelText:TextField;

	var mXPParentObject:UIObject;

	var mSaleLabel:TextField;

	var mTavernInfoClip:MovieClip;

	var mCharacterInfoClip:MovieClip;

	var mSkinInfoClip:MovieClip;

	var mSkinNameLabel:TextField;

	var mSkinNotAvailableLabel:TextField;

	var mStoryInfoClip:MovieClip;

	var mAttackStars:Vector<MovieClip>;

	var mDefenseStars:Vector<MovieClip>;

	var mSpeedStars:Vector<MovieClip>;

	var mAvatarSelector:MovieClip;

	var mHeroPic:MovieClip;

	var mHeroSelectionsToFlush:Map;

	var mTownHeader:TownHeader;

	var mHeroOffers:Map;

	var mSkinOffers:Map;

	var mScaledSlotIndex:Int = 0;

	var mHeroIds:Vector<UInt>;

	var mScrollSkinsLeftButton:UIButton;

	var mScrollSkinsRightButton:UIButton;

	var mSkinStartIndex:UInt = 0;

	var mSelectedSkin:GMSkin;

	var mChosenSkin:GMSkin;

	var mWantSkins:Bool = false;

	var mRecruitButton:UIButton;

	public function new(dbFacade:DBFacade, root:MovieClip, townHeader:TownHeader) {
		mHeroSlots = new Vector<UIButton>();
		mHeroSelectionsToFlush = new Map();
		mWeaponIcons3 = new Vector<UIObject>();
		mWeaponIcons4 = new Vector<UIObject>();
		mHeroIds = new Vector<UInt>();
		mHeroOffers = new Map();
		mSkinOffers = new Map();
		mAssetLoadingComponent = new AssetLoadingComponent(dbFacade);
		mLogicalWorkComponent = new LogicalWorkComponent(dbFacade, "UITavern");
		mRootMovieClip = root;
		ASCompat.setProperty((mRootMovieClip : ASAny).select_hero, "visible", false);
		mDBFacade = dbFacade;
		mTownHeader = townHeader;
		mWantSkins = mDBFacade.dbConfigManager.getConfigBoolean("want_skins", true);
		loadHeroOffers();
		loadSkinOffers();
		mChosenAvatarID = (0 : UInt);
		loadTavernInfo();
		loadAvatarChoiceArray();
	}

	function loadTavernInfo() {
		mHeroPic = ASCompat.coerce((mRootMovieClip : ASAny).UI_town_tavern_body.UI_town_tavern_avatar_pic, flash.display.MovieClip);
		var noSkinsMovieClip = ASCompat.coerce((mRootMovieClip : ASAny).UI_town_tavern_body.UI_town_tavern_avatar_info, flash.display.MovieClip);
		var skinsMovieClip = ASCompat.coerce((mRootMovieClip : ASAny).UI_town_tavern_body.UI_town_tavern_avatar_info_skin, flash.display.MovieClip);
		if (mWantSkins) {
			mTavernInfoClip = skinsMovieClip;
			noSkinsMovieClip.visible = false;
		} else {
			ASCompat.setProperty((mRootMovieClip : ASAny).select_hero, "visible", false);
			ASCompat.setProperty((mRootMovieClip : ASAny).skin_frame, "visible", false);
			mTavernInfoClip = noSkinsMovieClip;
			skinsMovieClip.visible = false;
			ASCompat.setProperty((mRootMovieClip : ASAny).UI_town_tavern_body.skin_frame, "visible", false);
		}
		mWeaponIcons3.push(new UIObject(mDBFacade,
			ASCompat.coerce((mTavernInfoClip : ASAny).character_info.weapons_3.weapon_icon_slot_0, flash.display.MovieClip)));
		mWeaponIcons3.push(new UIObject(mDBFacade,
			ASCompat.coerce((mTavernInfoClip : ASAny).character_info.weapons_3.weapon_icon_slot_1, flash.display.MovieClip)));
		mWeaponIcons3.push(new UIObject(mDBFacade,
			ASCompat.coerce((mTavernInfoClip : ASAny).character_info.weapons_3.weapon_icon_slot_2, flash.display.MovieClip)));
		mWeaponIcons4.push(new UIObject(mDBFacade,
			ASCompat.coerce((mTavernInfoClip : ASAny).character_info.weapons_4.weapon_icon_slot_0, flash.display.MovieClip)));
		mWeaponIcons4.push(new UIObject(mDBFacade,
			ASCompat.coerce((mTavernInfoClip : ASAny).character_info.weapons_4.weapon_icon_slot_1, flash.display.MovieClip)));
		mWeaponIcons4.push(new UIObject(mDBFacade,
			ASCompat.coerce((mTavernInfoClip : ASAny).character_info.weapons_4.weapon_icon_slot_2, flash.display.MovieClip)));
		mWeaponIcons4.push(new UIObject(mDBFacade,
			ASCompat.coerce((mTavernInfoClip : ASAny).character_info.weapons_4.weapon_icon_slot_3, flash.display.MovieClip)));
		mStoryInfoClip = ASCompat.coerce((mTavernInfoClip : ASAny).story_info, flash.display.MovieClip);
		mStoryInfoClip.visible = true;
		mAttackStars = new Vector<MovieClip>();
		ASCompat.ASArray.pushMultiple(mAttackStars, ASCompat.coerce((mStoryInfoClip : ASAny).attack_star_0, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).attack_star_1, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).attack_star_2, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).attack_star_3, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).attack_star_4, flash.display.MovieClip));
		mDefenseStars = new Vector<MovieClip>();
		ASCompat.ASArray.pushMultiple(mDefenseStars, ASCompat.coerce((mStoryInfoClip : ASAny).defense_star_0, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).defense_star_1, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).defense_star_2, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).defense_star_3, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).defense_star_4, flash.display.MovieClip));
		mSpeedStars = new Vector<MovieClip>();
		ASCompat.ASArray.pushMultiple(mSpeedStars, ASCompat.coerce((mStoryInfoClip : ASAny).speed_star_0, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).speed_star_1, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).speed_star_2, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).speed_star_3, flash.display.MovieClip),
			ASCompat.coerce((mStoryInfoClip : ASAny).speed_star_4, flash.display.MovieClip));
		Locale.setText(ASCompat.coerce((mStoryInfoClip : ASAny).likes_text, flash.text.TextField), "TAVERN_LIKES_LABEL");
		Locale.setText(ASCompat.coerce((mStoryInfoClip : ASAny).dislikes_text, flash.text.TextField), "TAVERN_DISLIKES_LABEL");
		Locale.setText(ASCompat.coerce((mStoryInfoClip : ASAny).attack_label, flash.text.TextField), "TAVERN_ATTACK_LABEL");
		Locale.setText(ASCompat.coerce((mStoryInfoClip : ASAny).defense_label, flash.text.TextField), "TAVERN_DEFENSE_LABEL");
		Locale.setText(ASCompat.coerce((mStoryInfoClip : ASAny).speed_label, flash.text.TextField), "TAVERN_SPEED_LABEL");
		mCharacterInfoClip = ASCompat.coerce((mTavernInfoClip : ASAny).character_info, flash.display.MovieClip);
		mCharacterInfoClip.visible = true;
		Locale.setText(ASCompat.coerce((mCharacterInfoClip : ASAny).weapon_types_text, flash.text.TextField), "TAVERN_WEAPON_DROP_RATES_LABEL");
		mSkinInfoClip = ASCompat.coerce((mRootMovieClip : ASAny).UI_town_tavern_body.UI_town_tavern_skin, flash.display.MovieClip);
		mSkinNameLabel = ASCompat.coerce((mSkinInfoClip : ASAny).skin_name_text, flash.text.TextField);
		mSkinNotAvailableLabel = ASCompat.coerce((mSkinInfoClip : ASAny).label_not_available, flash.text.TextField);
		Locale.setText(mSkinNotAvailableLabel, "TAVERN_SKIN_NOT_AVAILABLE");
		mSkinNotAvailableLabel.mouseEnabled = false;
		mSkinNotAvailableLabel.visible = false;
		mSkinVector = new Vector<UITavernSkinButton>();
		mSkinVector.push(new UITavernSkinButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).skin_slot_0, flash.display.MovieClip), skinSelected));
		mSkinVector.push(new UITavernSkinButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).skin_slot_1, flash.display.MovieClip), skinSelected));
		mSkinVector.push(new UITavernSkinButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).skin_slot_2, flash.display.MovieClip), skinSelected));
		mScrollSkinsLeftButton = new UIButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).moveLeft, flash.display.MovieClip));
		mScrollSkinsLeftButton.releaseCallback = function() {
			scrollSkins(-1);
		};
		mScrollSkinsRightButton = new UIButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).moveRight, flash.display.MovieClip));
		mScrollSkinsRightButton.releaseCallback = function() {
			scrollSkins(1);
		};
		mBuyButton = new UIButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).skin_buy_button, flash.display.MovieClip));
		mBuyButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		mBuyButtonCoin = new UIButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).buy_button_coins, flash.display.MovieClip));
		mBuyButtonCoin.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		ASCompat.setProperty((mBuyButtonCoin.root : ASAny).icons_bundle.cash, "visible", false);
		ASCompat.setProperty((mBuyButtonCoin.root : ASAny).icons_bundle.gift_icon, "visible", false);
		ASCompat.setProperty((mBuyButtonCoin.root : ASAny).original_price, "visible", false);
		ASCompat.setProperty((mBuyButtonCoin.root : ASAny).strike, "visible", false);
		mBuyButtonCash = new UIButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).buy_button_gems, flash.display.MovieClip));
		mBuyButtonCash.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		ASCompat.setProperty((mBuyButtonCash.root : ASAny).icons_bundle.coin, "visible", false);
		ASCompat.setProperty((mBuyButtonCash.root : ASAny).icons_bundle.gift_icon, "visible", false);
		ASCompat.setProperty((mBuyButtonCash.root : ASAny).original_price, "visible", false);
		ASCompat.setProperty((mBuyButtonCash.root : ASAny).strike, "visible", false);
		mRecruitButton = new UIButton(mDBFacade, ASCompat.coerce((mSkinInfoClip : ASAny).exclusive_offer, flash.display.MovieClip));
		mRecruitButton.releaseCallback = function() {
			StoreServicesController.showCashPage(mDBFacade, "tavernBuyButtonExclusiveOfferDragonKnight");
		};
		mRecruitButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		mRecruitButton.visible = false;
		mHeroRequiredForSkinPurchase = ASCompat.coerce((mSkinInfoClip : ASAny).hero_required_label, flash.display.MovieClip);
		Locale.setText(ASCompat.coerce((mHeroRequiredForSkinPurchase : ASAny).hero_label, flash.text.TextField),
			"PURCHASE_HERO_BEFORE_BUYING_SYTLE_TAVERN_LABEL");
		mSaleLabel = ASCompat.coerce((mTavernInfoClip : ASAny).sale_label, flash.text.TextField);
		mSaleLabel.visible = false;
		mXPParentObject = new UIObject(mDBFacade, ASCompat.coerce((mTavernInfoClip : ASAny).character_info.UI_XP, flash.display.MovieClip));
		mXPBar = new UIProgressBar(mDBFacade, ASCompat.coerce((mTavernInfoClip : ASAny).character_info.UI_XP.xp_bar, flash.display.MovieClip));
		if (ASCompat.toBool((mTavernInfoClip : ASAny).character_info.UI_XP.xp_bar_delta)) {
			ASCompat.setProperty((mTavernInfoClip : ASAny).character_info.UI_XP.xp_bar_delta, "visible", false);
		}
		mXPText = ASCompat.coerce((mTavernInfoClip : ASAny).character_info.UI_XP.xp_points, flash.text.TextField);
		mXPParentObject.setTooltip(mXPText);
		mXPParentObject.lockTooltipToParent(ASCompat.coerce((mTavernInfoClip : ASAny).character_info.UI_XP, flash.display.DisplayObjectContainer));
		mXPParentObject.tooltipDelay = 0;
		mXPBar.value = 0;
		mXPLevelText = ASCompat.coerce((mTavernInfoClip : ASAny).character_info.UI_XP.xp_level, flash.text.TextField);
		mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/UI/db_UI_town.swf"),
			function(param1:brain.assetRepository.SwfAsset) {
				var _loc2_ = param1.getClass("weapon_tavern_tooltip");
				var _loc3_ = param1.getClass("tavern_gloat");
				var _loc4_:UIObject;
				final __ax4_iter_542 = mWeaponIcons3;
				if (checkNullIteratee(__ax4_iter_542))
					for (_tmp_ in __ax4_iter_542) {
						_loc4_ = _tmp_;
						_loc4_.tooltip = ASCompat.coerce(ASCompat.createInstance(_loc2_, []), flash.display.MovieClip);
						_loc4_.tooltipPos = new Point(0, 0);
					}
				final __ax4_iter_543 = mWeaponIcons4;
				if (checkNullIteratee(__ax4_iter_543))
					for (_tmp_ in __ax4_iter_543) {
						_loc4_ = _tmp_;
						_loc4_.tooltip = ASCompat.coerce(ASCompat.createInstance(_loc2_, []), flash.display.MovieClip);
						_loc4_.tooltipPos = new Point(0, 0);
					}
			});
	}

	function loadAvatarChoiceArray() {
		var i:Int;
		var makeCallbackFunc:ASFunction;
		var keys:Array<ASAny>;
		var avatarStartIndex:UInt;
		mAvatarSelector = ASCompat.coerce((mRootMovieClip : ASAny).UI_town_tavern_body.UI_town_tavern_avatar_selector, flash.display.MovieClip);
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_0, flash.display.MovieClip)));
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_1, flash.display.MovieClip)));
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_2, flash.display.MovieClip)));
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_3, flash.display.MovieClip)));
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_4, flash.display.MovieClip)));
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_5, flash.display.MovieClip)));
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_6, flash.display.MovieClip)));
		mHeroSlots.push(new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).slot_7, flash.display.MovieClip)));
		i = 0;
		while (i < mHeroSlots.length) {
			if (ASCompat.toBool((mHeroSlots[i].root : ASAny).chosen)) {
				ASCompat.setProperty((mHeroSlots[i].root : ASAny).chosen, "visible", false);
			}
			mHeroSlots[i].rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
			makeCallbackFunc = function(param1:Int):ASFunction {
				var value = param1;
				return function() {
					populateAvatarInfo(value);
				};
			};
			mHeroSlots[i].releaseCallback = ASCompat.coerceFunction(makeCallbackFunc(i));
			i = i + 1;
		}
		mSelectorLeftScroll = new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).moveLeft, flash.display.MovieClip));
		mSelectorRightScroll = new UIButton(mDBFacade, ASCompat.coerce((mAvatarSelector : ASAny).moveRight, flash.display.MovieClip));
		mSelectorLeftScroll.releaseCallback = scrollLeft;
		mSelectorRightScroll.releaseCallback = scrollRight;
		mActiveAvatar = mDBFacade.dbAccountInfo.activeAvatarInfo;
		if (mActiveAvatar == null && mDBFacade.dbAccountInfo.inventoryInfo.avatars.size > 0) {
			keys = mDBFacade.dbAccountInfo.inventoryInfo.avatars.keysToArray();
			mActiveAvatar = ASCompat.coerce(mDBFacade.dbAccountInfo.inventoryInfo.avatars.itemFor(keys[0]), account.AvatarInfo);
		}
		avatarStartIndex = getActiveAvatarIndex();
		updateSelectorScrollButtons();
		mCurrentChosenIndex = (avatarStartIndex : Int);
		populateAvatarSelector();
		populateAvatarInfo((avatarStartIndex : Int));
	}

	function getActiveAvatarIndex():UInt {
		var _loc1_ = 0;
		if (mActiveAvatar != null) {
			_loc1_ = 0;
			while (_loc1_ < mHeroIds.length) {
				if (mHeroIds[_loc1_] == mActiveAvatar.avatarType) {
					if (_loc1_ < mAvatarSelectorStartIndex || _loc1_ >= mAvatarSelectorStartIndex + mHeroSlots.length) {
						mAvatarSelectorStartIndex = _loc1_ < mHeroSlots.length ? 0 : _loc1_ - mHeroSlots.length + 1;
					}
					return (_loc1_ - mAvatarSelectorStartIndex : UInt);
				}
				_loc1_++;
			}
		}
		mAvatarSelectorStartIndex = 0;
		return (0 : UInt);
	}

	function loadHeroOffers() {
		var _loc2_:GMOffer = null;
		var _loc3_ = 0;
		var _loc1_ = mDBFacade.gameMaster.Offers;
		var _loc4_:GMHero;
		final __ax4_iter_544 = mDBFacade.gameMaster.Heroes;
		if (checkNullIteratee(__ax4_iter_544))
			for (_tmp_ in __ax4_iter_544) {
				_loc4_ = _tmp_;
				mHeroIds.push(_loc4_.Id);
				_loc3_ = 0;
				while (_loc3_ < _loc1_.length) {
					_loc2_ = _loc1_[_loc3_];
					if (_loc2_.Tab == "HERO" && _loc2_.Location == "STORE" && !_loc2_.IsBundle && _loc2_.SaleTargetOffer == null && !_loc2_.IsCoinAltOffer) {
						if (_loc2_.Details[0].HeroId == _loc4_.Id) {
							mHeroOffers.add(_loc4_.Id, _loc2_);
							break;
						}
					}
					_loc3_++;
				}
			}
		ASCompat.ASVector.sort(mHeroIds, heroIdSort);
	}

	function loadSkinOffers() {
		var _loc3_:GMSkin;
		var __ax4_iter_545:Vector<GMSkin>;
		var _loc2_:GMOffer = null;
		var _loc4_ = 0;
		var _loc1_ = mDBFacade.gameMaster.Offers;
		_loc4_ = 0;
		while (_loc4_ < _loc1_.length) {
			_loc2_ = _loc1_[_loc4_];
			if (_loc2_.Tab == "SKIN" && _loc2_.Location == "STORE" && !_loc2_.IsBundle && !_loc2_.IsCoinAltOffer && _loc2_.isVisible()) {
				__ax4_iter_545 = mDBFacade.gameMaster.Skins;
				if (checkNullIteratee(__ax4_iter_545))
					for (_tmp_ in __ax4_iter_545) {
						_loc3_ = _tmp_;
						if (_loc2_.Details[0].SkinId == _loc3_.Id) {
							mSkinOffers.add(_loc3_.Id, _loc2_);
							break;
						}
					}
			}
			_loc4_++;
		}
	}

	function getSkinsToDisplay(gmHero:GMHero):Vector<GMSkin> {
		return mDBFacade.dbAccountInfo.inventoryInfo.getSkinsForHero(gmHero, mSkinOffers);
	}

	function heroIdSort(id1:UInt, id2:UInt):Int {
		if (id1 < id2) {
			return -1;
		}
		return 1;
	}

	public function animateEntry() {
		if (mDBFacade.featureFlags.getFlagValue("want-town-animations")) {
			UITownTweens.avatarFadeInTweenSequence(mHeroPic, mDBFacade);
			mTownHeader.rootMovieClip.visible = false;
			mLogicalWorkComponent.doLater(0.20833333333333334, function(param1:GameClock) {
				mTownHeader.animateHeader();
			});
			mTavernInfoClip.visible = false;
			mLogicalWorkComponent.doLater(0.16666666666666666, function(param1:GameClock) {
				UITownTweens.rightPanelTweenSequence(mTavernInfoClip, mDBFacade);
			});
			mAvatarSelector.visible = false;
			mLogicalWorkComponent.doLater(0.5, function(param1:GameClock) {
				UITownTweens.footerTweenSequence(mAvatarSelector, mDBFacade);
			});
		}
	}

	public function refresh() {
		var _loc2_ = 0;
		setupNavigationLinks();
		setupHeaderLinks();
		setupHeroSlotsNavigationLinks();
		setupUsableWeaponsMenuNavigations();
		_loc2_ = 0;
		while (_loc2_ < mHeroSlots.length) {
			if (ASCompat.toBool((mHeroSlots[_loc2_].root : ASAny).chosen)) {
				ASCompat.setProperty((mHeroSlots[_loc2_].root : ASAny).chosen, "visible", false);
			}
			_loc2_++;
		}
		mActiveAvatar = mDBFacade.dbAccountInfo.activeAvatarInfo;
		var _loc1_ = getActiveAvatarIndex();
		updateSelectorScrollButtons();
		mCurrentChosenIndex = (_loc1_ : Int);
		if (ASCompat.toBool((mHeroSlots[mCurrentChosenIndex].root : ASAny).chosen)) {
			ASCompat.setProperty((mHeroSlots[mCurrentChosenIndex].root : ASAny).chosen, "visible", true);
		}
		populateAvatarInfo((_loc1_ : Int));
		mTownHeader.title = Locale.getString("TAVERN_HEADER");
		populateAvatarSelector();
	}

	function populateAvatarSelector() {
		var _loc1_ = 0;
		_loc1_ = 0;
		while (_loc1_ < mHeroSlots.length) {
			if (mHeroIds.length > _loc1_ + mAvatarSelectorStartIndex) {
				loadAvatarHolderAtPosition(_loc1_ + mAvatarSelectorStartIndex, _loc1_);
			} else {
				ASCompat.setProperty((mHeroSlots[_loc1_].root : ASAny).xp_star, "visible", false);
			}
			_loc1_++;
		}
		updateChosenMarkers();
	}

	function loadAvatarHolderAtPosition(heroIndex:Int, vectorIndex:Int) {
		var gmSkin:GMSkin;
		var iconName:String;
		var swfFilePath:String;
		var gmHero = ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(mHeroIds[heroIndex]), gameMasterDictionary.GMHero);
		var avatarID = gmHero.Id;
		var avatarInfo = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(gmHero.Id);
		if (avatarInfo == null) {
			ASCompat.setProperty((mHeroSlots[vectorIndex].root : ASAny).xp_star, "visible", false);
			gmSkin = mDBFacade.gameMaster.getSkinByConstant(gmHero.DefaultSkin);
		} else {
			ASCompat.setProperty((mHeroSlots[vectorIndex].root : ASAny).xp_star, "visible", true);
			TextUtil.setText(ASCompat.coerce((mHeroSlots[vectorIndex].root : ASAny).xp_star.xp_text, flash.text.TextField), Std.string(avatarInfo.cloutLevel));
			gmSkin = mDBFacade.gameMaster.getSkinByType(avatarInfo.skinId);
		}
		iconName = gmSkin.IconName;
		swfFilePath = gmSkin.UISwfFilepath;
		ASCompat.setProperty((mHeroSlots[vectorIndex].root : ASAny).coming_soon, "visible", false);
		mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(swfFilePath), function(param1:brain.assetRepository.SwfAsset) {
			var _loc4_:ColorMatrix = null;
			var _loc3_ = vectorIndex + mAvatarSelectorStartIndex;
			if (_loc3_ >= mHeroIds.length || mHeroIds[_loc3_] != avatarID) {
				return;
			}
			var _loc5_ = param1.getClass(iconName);
			if (_loc5_ == null) {
				return;
			}
			var _loc2_ = ASCompat.coerce(ASCompat.createInstance(_loc5_, []), flash.display.MovieClip);
			_loc2_.scaleX *= 0.86;
			_loc2_.scaleY *= 0.86;
			if (ASCompat.toNumberField((mHeroSlots[vectorIndex].root : ASAny).avatar_icon, "numChildren") > 0) {
				(mHeroSlots[vectorIndex].root : ASAny).avatar_icon.removeChildAt(0);
			}
			(mHeroSlots[vectorIndex].root : ASAny).avatar_icon.addChildAt(_loc2_, 0);
			ASCompat.setProperty((mHeroSlots[vectorIndex].root : ASAny).avatar_mask, "visible", false);
			if (mDBFacade.dbAccountInfo.inventoryInfo.ownsItem(avatarID)) {
				ASCompat.setProperty((mHeroSlots[vectorIndex].root : ASAny).avatar_icon, "filters", []);
			} else {
				_loc4_ = new ColorMatrix();
				_loc4_.adjustSaturation(0.1);
				_loc4_.adjustBrightness(-64);
				_loc4_.adjustContrast(-0.5);
				ASCompat.setProperty((mHeroSlots[vectorIndex].root : ASAny).avatar_icon, "filters", [_loc4_.filter]);
			}
		});
	}

	function scrollLeft() {
		currentChosenIndex = mCurrentChosenIndex + 1;
		avatarSelectorStartIndex = mAvatarSelectorStartIndex - 1;
		handleScaledSlotIndex(1);
	}

	function scrollRight() {
		currentChosenIndex = mCurrentChosenIndex - 1;
		avatarSelectorStartIndex = mAvatarSelectorStartIndex + 1;
		handleScaledSlotIndex(-1);
	}

	public function selectPreviousHero() {
		selectAdjacentHero(-1);
	}

	public function selectNextHero() {
		selectAdjacentHero(1);
	}

	function selectAdjacentHero(direction:Int) {
		if (mHeroIds.length == 0) {
			return;
		}
		var _loc2_ = mAvatarSelectorStartIndex + mCurrentChosenIndex;
		_loc2_ = (_loc2_ + direction + mHeroIds.length) % mHeroIds.length;
		if (_loc2_ < mAvatarSelectorStartIndex) {
			avatarSelectorStartIndex = _loc2_;
		} else if (_loc2_ >= mAvatarSelectorStartIndex + mHeroSlots.length) {
			avatarSelectorStartIndex = _loc2_ - mHeroSlots.length + 1;
		}
		populateAvatarInfo(_loc2_ - mAvatarSelectorStartIndex);
		if (mSkinVector.length > 0 && mSkinVector[0].canBeFocused()) {
			mDBFacade.menuNavigationController.setFocusedUiObject(mSkinVector[0]);
		}
	}

	function scrollSkins(scrollAmount:Int) {
		var _loc3_ = ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(mHeroIds[mCurrentChosenIndex + mAvatarSelectorStartIndex]),
			gameMasterDictionary.GMHero);
		var _loc2_ = this.getSkinsToDisplay(_loc3_);
		var _loc4_ = mSkinStartIndex + scrollAmount;
		if (_loc4_ >= 0 && _loc4_ + mSkinVector.length <= (_loc2_.length : UInt)) {
			mSkinStartIndex = _loc4_;
			setUpSkinSelector();
		}
	}

	function handleScaledSlotIndex(count:Int) {
		mScaledSlotIndex += count;
		if (mScaledSlotIndex < 0) {
			mScaledSlotIndex = 0;
			populateAvatarInfo(0);
		}
		if (mScaledSlotIndex >= mHeroSlots.length) {
			mScaledSlotIndex = mHeroSlots.length - 1;
			populateAvatarInfo(mScaledSlotIndex);
		}
		resizeHeroSlots((mScaledSlotIndex : UInt));
	}

	function populateAvatarInfo(index:Int) {
		resizeHeroSlots((index : UInt));
		index += mAvatarSelectorStartIndex;
		if (index >= mHeroIds.length) {
			return;
		}
		var _loc3_ = ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(mHeroIds[index]), gameMasterDictionary.GMHero);
		chooseThisHero(_loc3_.Id, index - mAvatarSelectorStartIndex);
		TextUtil.setText(ASCompat.coerce((mTavernInfoClip : ASAny).avatar_name_text, flash.text.TextField),
			GameMasterLocale.getGameMasterSubString("SKIN_NAME", _loc3_.Constant).toUpperCase());
		var _loc2_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(_loc3_.Id);
		if (_loc2_ != null) {
			setXP(_loc2_.experience, _loc2_.mAscensionLevel, _loc3_);
			mDBFacade.steamAchievementsHelper.updateHeroLevelStat(_loc2_.gmHero.Constant, _loc2_.cloutLevel, _loc2_.mAscensionLevel);
		}
		mXPParentObject.visible = _loc2_ != null;
		populateWeaponIcons(index);
		populateHeroStars(_loc3_);
		var _loc4_ = determineSkinForHero(_loc3_);
		determineSkinSelectorStartIndex(_loc4_);
		skinSelected(_loc4_);
	}

	function populateHeroStars(gmHero:GMHero) {
		var _loc2_ = (0 : UInt);
		_loc2_ = (0 : UInt);
		while (_loc2_ < (mAttackStars.length:UInt)) {
			mAttackStars[(_loc2_ : Int)].visible = gmHero.AttackRating - 1 >= _loc2_;
			mDefenseStars[(_loc2_ : Int)].visible = gmHero.DefenseRating - 1 >= _loc2_;
			mSpeedStars[(_loc2_ : Int)].visible = gmHero.SpeedRating - 1 >= _loc2_;
			_loc2_++;
		}
	}

	function setupSkin(gmSkin:GMSkin) {
		var playerOwnsSelectedSkin:Bool;
		var avatarInfo:AvatarInfo;
		var playerOwnsAvatar:Bool;
		var gmHero:GMHero;
		mSkinNotAvailableLabel.visible = false;
		mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(gmSkin.PortraitName), function(param1:brain.assetRepository.SwfAsset) {
			var _loc5_ = param1.getClass(gmSkin.BackgroundClassName);
			var _loc3_ = param1.getClass(gmSkin.PortraitClassName);
			if (_loc5_ == null || _loc3_ == null) {
				return;
			}
			var _loc4_ = new MovieClip();
			_loc4_.addChild(ASCompat.coerce(ASCompat.createInstance(_loc5_, []), flash.display.DisplayObject));
			_loc4_.addChild(ASCompat.coerce(ASCompat.createInstance(_loc3_, []), flash.display.DisplayObject));
			var _loc2_ = new MovieClipRenderController(mDBFacade, _loc4_);
			_loc2_.play();
			if (mHeroPic.numChildren > 0) {
				mHeroPic.removeChildAt(0);
			}
			mHeroPic.addChildAt(_loc4_, 0);
		});
		playerOwnsSelectedSkin = mDBFacade.dbAccountInfo.inventoryInfo.doesPlayerOwnSkin(gmSkin.Id);
		avatarInfo = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mChosenAvatarID);
		playerOwnsAvatar = avatarInfo != null;
		if (playerOwnsAvatar) {
			setupBuyButtonWithSkin(gmSkin, true);
		} else {
			gmHero = ASCompat.coerce(mDBFacade.gameMaster.heroByConstant.itemFor(gmSkin.ForHero), gameMasterDictionary.GMHero);
			if (gmHero.DefaultSkin == gmSkin.Constant) {
				setupBuyButtonForHero(gmHero);
			} else {
				setupBuyButtonWithSkin(gmSkin, false);
			}
		}
		TextUtil.setText(mSkinNameLabel, GameMasterLocale.getGameMasterSubString("SKIN_NAME", gmSkin.Constant).toUpperCase());
		setUpSkinSelector();
	}

	function setupBuyButtonWithSkin(gmSkin:GMSkin, ownsHero:Bool) {
		var nowTime:Float;
		var offer:GMOffer;
		var comingSoonText:String;
		var timeRemaining:Float;
		var daysRemaining:Float;
		var hoursRemaining:Float;
		var saleOffer:GMOffer;
		var currentOffer:GMOffer;
		mBuyButtonCoin.visible = false;
		mBuyButtonCash.visible = false;
		mRecruitButton.visible = false;
		ASCompat.setProperty((mSkinInfoClip : ASAny).label_or, "visible", false);
		mSkinNotAvailableLabel.visible = false;
		if (mDBFacade.dbAccountInfo.inventoryInfo.doesPlayerOwnSkin(gmSkin.Id)) {
			mBuyButton.visible = false;
			mHeroRequiredForSkinPurchase.visible = false;
			return;
		}
		nowTime = ASCompat.ASDate.getTime(GameClock.date);
		offer = ASCompat.coerce(mSkinOffers.itemFor(gmSkin.Id), gameMasterDictionary.GMOffer);
		if (offer != null) {
			if (offer.StartDate != null && ASCompat.ASDate.getTime(offer.StartDate) >= nowTime) {
				mBuyButton.visible = false;
				mHeroRequiredForSkinPurchase.visible = false;
				mSkinNotAvailableLabel.visible = true;
				comingSoonText = Locale.getString("TAVERN_SKIN_COMING_SOON");
				timeRemaining = ASCompat.ASDate.getTime(offer.StartDate) - nowTime;
				daysRemaining = timeRemaining / 86400000;
				if (daysRemaining > 1) {
					comingSoonText += Std.string(Math.fceil(daysRemaining)) + Locale.getString("SKIN_DAYS_LEFT");
				} else {
					hoursRemaining = timeRemaining / 3600000;
					if (hoursRemaining > 1) {
						comingSoonText += Std.string(Math.ffloor(hoursRemaining)) + Locale.getString("SKIN_HOURS_LEFT");
					} else {
						comingSoonText += Std.string(Math.ffloor(hoursRemaining)) + Locale.getString("SKIN_MINS_LEFT");
					}
				}
				setSkinStatusText(comingSoonText);
				return;
			}
			if (offer.EndDate != null && ASCompat.ASDate.getTime(offer.EndDate) <= nowTime) {
				mBuyButton.visible = false;
				mHeroRequiredForSkinPurchase.visible = false;
				mSkinNotAvailableLabel.visible = true;
				setSkinStatusText(Locale.getString("TAVERN_SKIN_SOLD_OUT"));
				return;
			}
		}
		if (offer == null) {
			mBuyButton.visible = false;
			mHeroRequiredForSkinPurchase.visible = false;
			mSkinNotAvailableLabel.visible = true;
			setSkinStatusText(Locale.getString("TAVERN_SKIN_NOT_AVAILABLE"));
			return;
		}
		mBuyButton.visible = true;
		mBuyButton.enabled = true;
		Locale.setText(mBuyButton.label, "SKIN_BUY_BUTTON_BUY_TEXT");
		saleOffer = offer.isOnSaleNow;
		currentOffer = saleOffer != null ? saleOffer : offer;
		ASCompat.setProperty((mBuyButton.root : ASAny).cost_text, "visible", true);
		TextUtil.setText(ASCompat.coerce((mBuyButton.root : ASAny).cost_text, flash.text.TextField), Std.string(currentOffer.Price));
		ASCompat.setProperty((mBuyButton.root : ASAny).cash_icon, "visible", currentOffer.CurrencyType == GMOffer.PREMIUM_CURRENCY);
		ASCompat.setProperty((mBuyButton.root : ASAny).coin_icon, "visible", currentOffer.CurrencyType == GMOffer.BASIC_CURRENCY);
		ASCompat.setProperty((mBuyButton.root : ASAny).dlc_cash_icon, "visible", currentOffer.CurrencyType == GMOffer.DLC_CURRENCY);
		mBuyButton.releaseCallback = function() {
			buySkin(gmSkin.Id);
		};
		if (currentOffer.CurrencyType == GMOffer.DLC_CURRENCY) {
			mBuyButton.visible = true;
			mBuyButtonCoin.visible = false;
			mBuyButtonCash.visible = false;
			ASCompat.setProperty((mSkinInfoClip : ASAny).label_or, "visible", false);
			mRecruitButton.visible = false;
			ASCompat.setProperty((mBuyButton.root : ASAny).cost_text, "visible", false);
			ASCompat.setProperty((mBuyButton.root : ASAny).cash_icon, "visible", currentOffer.CurrencyType == GMOffer.PREMIUM_CURRENCY);
			ASCompat.setProperty((mBuyButton.root : ASAny).coin_icon, "visible", currentOffer.CurrencyType == GMOffer.BASIC_CURRENCY);
			ASCompat.setProperty((mBuyButton.root : ASAny).dlc_cash_icon, "visible", currentOffer.CurrencyType == GMOffer.DLC_CURRENCY);
			mBuyButton.releaseCallback = function() {
				mDBFacade.overlaySteamBasedOnAppId(offer.SteamAppId);
			};
		}
		if (ownsHero) {
			mBuyButton.enabled = true;
			mHeroRequiredForSkinPurchase.visible = false;
		} else {
			mBuyButton.enabled = false;
			mHeroRequiredForSkinPurchase.visible = true;
		}
		if (offer != null
			&& offer.SaleStartDate != null
			&& offer.SaleEndDate != null
			&& ASCompat.ASDate.getTime(offer.SaleStartDate) <= nowTime
			&& ASCompat.ASDate.getTime(offer.SaleEndDate) > nowTime) {
			Locale.setText(mBuyButton.label, "TAVERN_SKIN_ON_SALE");
		}
	}

	function setSkinStatusText(text:String) {
		TextUtil.setText(mSkinNotAvailableLabel, text, 1.55);
		TextUtil.fitToField(mSkinNotAvailableLabel);
	}

	function setupBuyButtonForHero(gmHero:GMHero) {
		var offer:GMOffer;
		var saleOffer:GMOffer;
		var coinOffer:GMOffer;
		var coinSaleOffer:GMOffer;
		var currentOffer:GMOffer;
		var currentCoinOffer:GMOffer;
		mSkinNotAvailableLabel.visible = false;
		mBuyButton.visible = true;
		mBuyButton.enabled = true;
		Locale.setText(mBuyButton.label, "TAVERN_BUY_HERO_BUTTON_TEXT");
		offer = ASCompat.coerce(mHeroOffers.itemFor(gmHero.Id), gameMasterDictionary.GMOffer);
		saleOffer = offer.isOnSaleNow;
		coinOffer = offer.CoinOffer;
		coinSaleOffer = coinOffer != null ? coinOffer.isOnSaleNow : null;
		currentOffer = saleOffer != null ? saleOffer : offer;
		currentCoinOffer = coinSaleOffer != null ? coinSaleOffer : coinOffer;
		mHeroRequiredForSkinPurchase.visible = false;
		if (gmHero.IsExclusive) {
			mRecruitButton.visible = true;
			mBuyButton.visible = false;
			mBuyButtonCoin.visible = false;
			mBuyButtonCash.visible = false;
			ASCompat.setProperty((mSkinInfoClip : ASAny).label_or, "visible", false);
			return;
		}
		if (coinOffer != null) {
			mBuyButton.visible = false;
			mBuyButtonCoin.visible = true;
			mBuyButtonCash.visible = true;
			ASCompat.setProperty((mSkinInfoClip : ASAny).label_or, "visible", true);
			mRecruitButton.visible = false;
			TextUtil.setText(mBuyButtonCash.label, Std.string(currentOffer.Price));
			TextUtil.setText(mBuyButtonCoin.label, Std.string(currentCoinOffer.Price));
			mBuyButtonCash.releaseCallback = function() {
				buyThisHero(currentOffer, (mCurrentChosenIndex : UInt));
			};
			mBuyButtonCoin.releaseCallback = function() {
				buyThisHero(currentCoinOffer, (mCurrentChosenIndex : UInt));
			};
		} else {
			mBuyButton.visible = true;
			mBuyButtonCoin.visible = false;
			mBuyButtonCash.visible = false;
			ASCompat.setProperty((mSkinInfoClip : ASAny).label_or, "visible", false);
			mRecruitButton.visible = false;
			ASCompat.setProperty((mBuyButton.root : ASAny).cost_text, "visible", true);
			TextUtil.setText(ASCompat.coerce((mBuyButton.root : ASAny).cost_text, flash.text.TextField), Std.string(currentOffer.Price));
			ASCompat.setProperty((mBuyButton.root : ASAny).cash_icon, "visible", currentOffer.CurrencyType == GMOffer.PREMIUM_CURRENCY);
			ASCompat.setProperty((mBuyButton.root : ASAny).coin_icon, "visible", currentOffer.CurrencyType == GMOffer.BASIC_CURRENCY);
			ASCompat.setProperty((mBuyButton.root : ASAny).dlc_cash_icon, "visible", currentOffer.CurrencyType == GMOffer.DLC_CURRENCY);
			mBuyButton.releaseCallback = function() {
				buyThisHero(currentOffer, (mCurrentChosenIndex : UInt));
			};
		}
	}

	function determineSkinForHero(gmHero:GMHero):GMSkin {
		var _loc3_:GMSkin = null;
		var _loc2_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(gmHero.Id);
		if (_loc2_ != null) {
			if (mHeroSelectionsToFlush.hasKey(gmHero.Id)) {
				_loc3_ = mDBFacade.gameMaster.getSkinByType((ASCompat.toInt(mHeroSelectionsToFlush.itemFor(gmHero.Id)) : UInt));
			} else {
				_loc3_ = mDBFacade.gameMaster.getSkinByType(_loc2_.skinId);
			}
			if (_loc3_ == null) {
				Logger.warn("Unable to get gmSKin for skinId: " + _loc2_.skinId);
			}
		}
		if (_loc3_ == null) {
			_loc3_ = mDBFacade.dbAccountInfo.inventoryInfo.getDefaultSkinForHero(gmHero);
		}
		return _loc3_;
	}

	function determineSkinSelectorStartIndex(gmSkin:GMSkin) {
		var _loc4_ = (0 : UInt);
		var _loc3_ = ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(mHeroIds[mCurrentChosenIndex + mAvatarSelectorStartIndex]),
			gameMasterDictionary.GMHero);
		var _loc2_ = this.getSkinsToDisplay(_loc3_);
		_loc4_ = (0 : UInt);
		while (_loc4_ < (_loc2_.length:UInt)) {
			if (_loc2_[(_loc4_ : Int)].Id == gmSkin.Id) {
				if (_loc4_ < (mSkinVector.length:UInt)) {
					mSkinStartIndex = (0 : UInt);
				} else {
					mSkinStartIndex = (ASCompat.floatToInt((_loc4_ : Float) - mSkinVector.length + 1) : UInt);
				}
				return;
			}
			_loc4_++;
		}
		mSkinStartIndex = (0 : UInt);
	}

	function skinSelected(gmSkin:GMSkin) {
		mSelectedSkin = gmSkin;
		if (gmSkin != null) {
			TextUtil.setText(ASCompat.coerce((mStoryInfoClip : ASAny).avatar_description_text, flash.text.TextField),
				GameMasterLocale.getGameMasterSubString("SKIN_DESCRIPTION", gmSkin.Constant), 1.55);
			TextUtil.setText(ASCompat.coerce((mStoryInfoClip : ASAny).avatar_likes_text, flash.text.TextField),
				GameMasterLocale.getGameMasterSubString("SKIN_LIKES", gmSkin.Constant).toUpperCase());
			TextUtil.setText(ASCompat.coerce((mStoryInfoClip : ASAny).avatar_dislikes_text, flash.text.TextField),
				GameMasterLocale.getGameMasterSubString("SKIN_DISLIKES", gmSkin.Constant).toUpperCase());
			TextUtil.setText(ASCompat.coerce((mStoryInfoClip : ASAny).avatar_nickname_text, flash.text.TextField),
				GameMasterLocale.getGameMasterSubString("SKIN_NICKNAME", gmSkin.Constant).toUpperCase());
		}
		var _loc4_ = mDBFacade.dbAccountInfo.inventoryInfo.doesPlayerOwnSkin(gmSkin.Id);
		var _loc3_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mChosenAvatarID);
		var _loc2_ = _loc3_ != null;
		if (_loc2_) {
			if (_loc4_) {
				if (mHeroSelectionsToFlush.hasKey(_loc3_.gmHero.Id)) {
					mHeroSelectionsToFlush.replaceFor(_loc3_.gmHero.Id, gmSkin.Id);
				} else {
					mHeroSelectionsToFlush.add(_loc3_.gmHero.Id, gmSkin.Id);
				}
				mChosenSkin = gmSkin;
			}
		} else {
			mChosenSkin = null;
		}
		setupSkin(mSelectedSkin);
	}

	function setHeroAndSkin() {
		var _loc4_ = (0 : UInt);
		var _loc3_ = (0 : UInt);
		var _loc2_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mAvatarIdToMakeActiveAvatar);
		if (_loc2_ == null) {
			Logger.error("Trying to set active avatar to an avatar the user does no own.");
			return;
		}
		if (mActiveAvatar.id != _loc2_.id) {
			changeActiveAvatarRPC(mAvatarIdToMakeActiveAvatar);
		}
		var _loc1_ = ASCompat.reinterpretAs(mHeroSelectionsToFlush.iterator(), IMapIterator);
		while (ASCompat.toBool(_loc1_.next())) {
			_loc3_ = (ASCompat.toInt(_loc1_.key) : UInt);
			_loc4_ = ASCompat.asUint(_loc1_.current);
			setSkinOnAvatar(_loc3_, _loc4_);
		}
		mHeroSelectionsToFlush.clear();
	}

	function setSkinOnAvatar(heroId:UInt, skinId:UInt) {
		var _loc4_ = false;
		var _loc3_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(heroId);
		if (_loc3_ != null) {
			_loc4_ = mDBFacade.dbAccountInfo.inventoryInfo.doesPlayerOwnSkin(skinId);
			if (!_loc4_) {
				Logger.error("Trying to set skin as active that the user does no own.");
				return;
			}
			if (_loc3_.skinId != skinId) {
				_loc3_.skinId = skinId;
				if (mActiveAvatar.id == _loc3_.id) {
					mActiveAvatar.skinId = skinId;
				}
				_loc3_.RPC_updateAvatarSkin();
				mDBFacade.metrics.log("StyleSet", {
					"heroType": heroId,
					"styleType": skinId
				});
			}
		}
	}

	function setUpSkinSelector() {
		var _loc3_ = (0 : UInt);
		var _loc2_ = ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(mHeroIds[mCurrentChosenIndex + mAvatarSelectorStartIndex]),
			gameMasterDictionary.GMHero);
		var _loc1_ = this.getSkinsToDisplay(_loc2_);
		_loc3_ = (0 : UInt);
		while (_loc3_ < (mSkinVector.length:UInt)) {
			if ((_loc1_.length : UInt) > _loc3_ + mSkinStartIndex) {
				mSkinVector[(_loc3_ : Int)].selected = false;
				if (mSelectedSkin != null && mSelectedSkin.Id == _loc1_[(_loc3_ + mSkinStartIndex : Int)].Id) {
					mSkinVector[(_loc3_ : Int)].selected = true;
				}
				mSkinVector[(_loc3_ : Int)].chosen = false;
				if (mChosenSkin != null && mChosenSkin.Id == _loc1_[(_loc3_ + mSkinStartIndex : Int)].Id) {
					mSkinVector[(_loc3_ : Int)].chosen = true;
				}
				mSkinVector[(_loc3_ : Int)].gmSkin = _loc1_[(_loc3_ + mSkinStartIndex : Int)];
				mSkinVector[(_loc3_ : Int)].visible = true;
			} else {
				mSkinVector[(_loc3_ : Int)].visible = false;
			}
			_loc3_++;
		}
		mScrollSkinsLeftButton.enabled = false;
		mScrollSkinsRightButton.enabled = false;
		if (_loc1_.length > mSkinVector.length) {
			if (mSkinStartIndex > 0) {
				mScrollSkinsLeftButton.enabled = true;
			}
			if (mSkinStartIndex + mSkinVector.length < (_loc1_.length:UInt)) {
				mScrollSkinsRightButton.enabled = true;
			}
		}
	}

	function resizeHeroSlots(selectedIndex:UInt) {
		var _loc2_ = (0 : UInt);
		mScaledSlotIndex = (selectedIndex : Int);
		_loc2_ = (0 : UInt);
		while (_loc2_ < (mHeroSlots.length:UInt)) {
			if (_loc2_ == selectedIndex) {
				select(mHeroSlots[(_loc2_ : Int)].root);
			} else {
				deselect(mHeroSlots[(_loc2_ : Int)].root);
			}
			_loc2_++;
		}
	}

	public function select(root:MovieClip) {
		root.scaleX = 1.25;
		root.scaleY = 1.25;
	}

	public function deselect(root:MovieClip) {
		root.scaleX = 1;
		root.scaleY = 1;
	}

	function setXP(xp:UInt, ascensionLevel:UInt, gmHero:GMHero) {
		mXPBar.value = xp;
		var _loc6_ = gmHero.getLevelFromExp(xp, ascensionLevel);
		var _loc5_ = xp;
		var _loc4_ = (gmHero.getLevelIndex(xp, (ascensionLevel : Int)) : UInt);
		var _loc8_ = (ASCompat.toInt(_loc4_ > 0 ? gmHero.getExpFromIndex(_loc4_ - 1) : 0) : UInt);
		var _loc7_ = gmHero.getExpFromIndex(_loc4_);
		TextUtil.setText(mXPLevelText, Std.string(_loc6_));
		mXPBar.value = ((_loc5_ : Float) - (_loc8_ : Float)) / ((_loc7_ : Float) - (_loc8_ : Float));
		TextUtil.setText(mXPText, Std.string(_loc5_) + " / " + Std.string(_loc7_));
	}

	public function populateWeaponIcons(index:Int) {
		var masterType:GMWeaponMastertype;
		var masterTypeString:String;
		var weaponIconIndex:UInt;
		var weaponIconCallback:ASFunction = function(param1:Int, param2:GMWeaponMastertype, param3:Float):ASFunction {
			var index = param1;
			var subType = param2;
			var dropChance = param3;
			if (subType.DontShowInTavern) {
				return null;
			}
			return function(param1:brain.assetRepository.SwfAsset) {
				var _loc5_ = param1.getClass(subType.Icon);
				var _loc4_ = ASCompat.coerce(ASCompat.createInstance(_loc5_, []), flash.display.MovieClip);
				var _loc6_ = ASCompat.coerce((mWeaponIconsVector[index].root : ASAny).bg_slot, flash.display.MovieClip);
				var _loc3_ = (ASCompat.floatToInt(_loc6_.width <= _loc6_.height ? (ASCompat.floatToInt(_loc6_.width * (1 / _loc6_.scaleX)) : UInt) : (ASCompat.floatToInt(_loc6_.height * (1 / _loc6_.scaleY)) : UInt)) : UInt);
				UIObject.scaleToFit(_loc4_, _loc3_);
				var _loc2_ = ASCompat.coerce(cast((mWeaponIconsVector[index].root : ASAny).bg_slot, flash.display.DisplayObjectContainer)
					.getChildByName("weaponIcon"),
					flash.display.MovieClip);
				if (ASCompat.toNumberField((mWeaponIconsVector[index].root : ASAny).bg_slot, "numChildren") > 0 && _loc2_ != null) {
					(mWeaponIconsVector[index].root : ASAny).bg_slot.removeChild(_loc2_);
				}
				mWeaponIconsVector[index].visible = true;
				(mWeaponIconsVector[index].root : ASAny).bg_slot.addChild(_loc4_);
				_loc4_.name = "weaponIcon";
				var _loc7_ = Math.fround(dropChance * 1000) / 10;
				Locale.setText(ASCompat.coerce((mWeaponIconsVector[index].tooltip : ASAny).title_label, flash.text.TextField),
					"TAVERN_WEAPON_DROP_RATE_TOOLTIP", {
						"RATE": Std.string(_loc7_)
					}, 1.64);
			};
		};
		var heroId = mHeroIds[index];
		var allowedWeaponSubTypes = (mDBFacade.gameMaster.heroById.itemFor(heroId).getAllowedWeaponSubTypes() : Vector<String>);
		var masterTypeVector = new Vector<GMWeaponMastertype>();
		if (checkNullIteratee(allowedWeaponSubTypes))
			for (_tmp_ in allowedWeaponSubTypes) {
				masterTypeString = _tmp_;
				masterType = ASCompat.coerce(mDBFacade.gameMaster.weaponSubtypeByConstant.itemFor(masterTypeString), gameMasterDictionary.GMWeaponMastertype);
				if (masterType != null) {
					if (!masterType.DontShowInTavern) {
						masterTypeVector.push(masterType);
					}
				}
			}
		if (masterTypeVector.length == 3) {
			mWeaponIconsVector = mWeaponIcons3;
			ASCompat.setProperty((mTavernInfoClip : ASAny).character_info.weapons_3, "visible", true);
			ASCompat.setProperty((mTavernInfoClip : ASAny).character_info.weapons_4, "visible", false);
			mScrollSkinsRightButton.clearRightNavigation();
			mWeaponIcons3[0].clearLeftNavigation();
			mScrollSkinsRightButton.isToTheLeftOf(mWeaponIcons3[0]);
		} else if (masterTypeVector.length == 4) {
			mWeaponIconsVector = mWeaponIcons4;
			ASCompat.setProperty((mTavernInfoClip : ASAny).character_info.weapons_3, "visible", false);
			ASCompat.setProperty((mTavernInfoClip : ASAny).character_info.weapons_4, "visible", true);
			mScrollSkinsRightButton.clearRightNavigation();
			mWeaponIcons4[0].clearLeftNavigation();
			mScrollSkinsRightButton.isToTheLeftOf(mWeaponIcons4[0]);
		} else {
			Logger.warn("UITavern is not set up to deal with anything but 3 or 4 weaponSubTypes.");
			mWeaponIconsVector = mWeaponIcons3;
			ASCompat.setProperty((mTavernInfoClip : ASAny).character_info.weapons_3, "visible", true);
			ASCompat.setProperty((mTavernInfoClip : ASAny).character_info.weapons_4, "visible", false);
		}
		weaponIconIndex = (0 : UInt);
		if (checkNullIteratee(masterTypeVector))
			for (_tmp_ in masterTypeVector) {
				masterType = _tmp_;
				mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(masterType.UISwfFilepath),
					ASCompat.coerceFunction(weaponIconCallback(weaponIconIndex, masterType,
						mDBFacade.gameMaster.getHeroWeaponDropChance(heroId, masterType.Constant))));
				weaponIconIndex = weaponIconIndex + 1;
				if (weaponIconIndex == (mWeaponIconsVector.length : UInt)) {
					break;
				}
			}
	}

	public function processChosenAvatar() {
		setHeroAndSkin();
	}

	function chooseThisHero(avatarID:UInt, index:Int) {
		var _loc3_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(avatarID);
		if (_loc3_ != null) {
			mAvatarIdToMakeActiveAvatar = _loc3_.gmHero.Id;
			updateChosenMarkers();
		}
		mCurrentChosenIndex = index;
		mChosenAvatarID = avatarID;
	}

	function updateChosenMarkers() {
		var _loc2_ = 0;
		var _loc1_ = 0;
		_loc2_ = 0;
		while (_loc2_ < mHeroSlots.length) {
			_loc1_ = _loc2_ + mAvatarSelectorStartIndex;
			if (ASCompat.toBool((mHeroSlots[_loc2_].root : ASAny).chosen)) {
				ASCompat.setProperty((mHeroSlots[_loc2_].root : ASAny).chosen,
					"visible", _loc1_ < mHeroIds.length && mHeroIds[_loc1_] == mAvatarIdToMakeActiveAvatar);
			}
			_loc2_++;
		}
	}

	function buyThisHero(offer:GMOffer, index:UInt) {
		StoreServicesController.tryBuyOffer(mDBFacade, offer, function(param1:ASAny) {
			var _loc2_ = offer.Details[0].HeroId;
			UIBragFeedPost.buyHeroSuccess(mTownHeader, ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(_loc2_), gameMasterDictionary.GMHero), mDBFacade,
				mAssetLoadingComponent);
			populateAvatarInfo((index : Int));
			populateAvatarSelector();
		});
	}

	function buySkin(skinId:UInt) {
		var offer = ASCompat.coerce(mSkinOffers.itemFor(skinId), gameMasterDictionary.GMOffer);
		var saleOffer = offer.isOnSaleNow;
		var currentOffer = saleOffer != null ? saleOffer : offer;
		StoreServicesController.tryBuyOffer(mDBFacade, currentOffer, function(param1:ASAny) {
			var _loc3_ = mDBFacade.gameMaster.getSkinByType(skinId);
			UIBragFeedPost.buySkinSuccess(_loc3_, mDBFacade, mAssetLoadingComponent);
			var _loc2_ = ASCompat.coerce(mDBFacade.gameMaster.heroByConstant.itemFor(_loc3_.ForHero), gameMasterDictionary.GMHero);
			if (_loc2_ == null) {
				Logger.error("Unable to find gmHero by constant: " + _loc3_.ForHero);
			}
			if (_loc2_ != null && mHeroSelectionsToFlush.hasKey(_loc2_.Id)) {
				mHeroSelectionsToFlush.removeKey(_loc2_.Id);
			}
			populateAvatarInfo(mCurrentChosenIndex);
			populateAvatarSelector();
		});
	}

	@:isVar public var avatarSelectorStartIndex(get, set):Int;

	public function set_avatarSelectorStartIndex(value:Int):Int {
		if (value == mAvatarSelectorStartIndex) {
			return value;
		}
		mAvatarSelectorStartIndex = value;
		populateAvatarSelector();
		updateSelectorScrollButtons();
		return value;
	}

	@:isVar var canScrollSelectorLeft(get, never):Bool;

	function get_canScrollSelectorLeft():Bool {
		return mAvatarSelectorStartIndex > 0;
	}

	@:isVar var canScrollSelectorRight(get, never):Bool;

	function get_canScrollSelectorRight():Bool {
		return mAvatarSelectorStartIndex + mHeroSlots.length < mHeroIds.length;
	}

	function updateSelectorScrollButtons() {
		mSelectorLeftScroll.visible = canScrollSelectorLeft;
		mSelectorRightScroll.visible = canScrollSelectorRight;
	}

	function rotateSelectorLeft() {
		if (canScrollSelectorLeft) {
			scrollLeft();
		}
	}

	function rotateSelectorRight() {
		if (canScrollSelectorRight) {
			scrollRight();
		}
	}

	@:isVar public var currentChosenIndex(never, set):Int;

	public function set_currentChosenIndex(value:Int):Int {
		return mCurrentChosenIndex = value;
	}

	function get_avatarSelectorStartIndex():Int {
		return mAvatarSelectorStartIndex;
	}

	function changeActiveAvatarRPC(heroId:UInt) {
		mDBFacade.dbAccountInfo.changeActiveAvatarRPC(heroId);
	}

	public function destroy() {
		var _loc1_ = 0;
		if (mLogicalWorkComponent != null) {
			mLogicalWorkComponent.destroy();
			mLogicalWorkComponent = null;
		}
		mAssetLoadingComponent.destroy();
		_loc1_ = 0;
		while (_loc1_ < mHeroSlots.length) {
			if (mHeroSlots[_loc1_] != null) {
				mHeroSlots[_loc1_].destroy();
			}
			_loc1_++;
		}
		_loc1_ = 0;
		while (_loc1_ < mWeaponIcons3.length) {
			if (mWeaponIcons3[_loc1_] != null) {
				mWeaponIcons3[_loc1_].destroy();
			}
			_loc1_++;
		}
		_loc1_ = 0;
		while (_loc1_ < mWeaponIcons4.length) {
			if (mWeaponIcons4[_loc1_] != null) {
				mWeaponIcons4[_loc1_].destroy();
			}
			_loc1_++;
		}
		if (mSelectorRightScroll != null) {
			mSelectorRightScroll.destroy();
		}
		if (mSelectorLeftScroll != null) {
			mSelectorLeftScroll.destroy();
		}
		if (mXPBar != null) {
			mXPBar.destroy();
		}
		if (mXPParentObject != null) {
			mXPParentObject.destroy();
		}
		if (mSkinVector != null) {
			_loc1_ = 0;
			while (_loc1_ < mSkinVector.length) {
				if (mSkinVector[_loc1_] != null) {
					mSkinVector[_loc1_].destroy();
				}
				_loc1_++;
			}
			mSkinVector = null;
		}
		if (mScrollSkinsLeftButton != null) {
			mScrollSkinsLeftButton.destroy();
		}
		mScrollSkinsLeftButton = null;
		if (mScrollSkinsRightButton != null) {
			mScrollSkinsRightButton.destroy();
		}
		mScrollSkinsRightButton = null;
		if (mBuyButton != null) {
			mBuyButton.destroy();
		}
		mBuyButton = null;
		if (mBuyButtonCoin != null) {
			mBuyButtonCoin.destroy();
		}
		mBuyButtonCoin = null;
		if (mBuyButtonCash != null) {
			mBuyButtonCash.destroy();
		}
		mBuyButtonCash = null;
		if (mRecruitButton != null) {
			mRecruitButton.destroy();
		}
		mRecruitButton = null;
		mTavernInfoClip = null;
		mTownHeader = null;
	}

	public function setupHeaderLinks() {
		mTownHeader.addCoinButton.isAbove(mSkinVector[0]);
		mTownHeader.addGemButton.isAbove(mSkinVector[1]);
		mTownHeader.closeButton.isAbove(mSkinVector[2]);
	}

	function setupNavigationLinks() {
		mScrollSkinsLeftButton.isToTheLeftOf(mSkinVector[0]);
		mSkinVector[0].isToTheLeftOf(mSkinVector[1]);
		mSkinVector[1].isToTheLeftOf(mSkinVector[2]);
		mSkinVector[2].isToTheLeftOf(mScrollSkinsRightButton);
		mSkinVector[0].downNavigation = mBuyButton;
		mSkinVector[1].downNavigation = mBuyButton;
		mSkinVector[2].downNavigation = mBuyButton;
		mBuyButton.upNavigation = mSkinVector[0];
		mBuyButton.downNavigation = mHeroSlots[0];
		mHeroSlots[0].upNavigation = mBuyButton;
	}

	public function setupHeroSlotsNavigationLinks() {
		mHeroSlots[0].isToTheLeftOf(mHeroSlots[1]);
		mHeroSlots[1].isToTheLeftOf(mHeroSlots[2]);
		mHeroSlots[2].isToTheLeftOf(mHeroSlots[3]);
		mHeroSlots[3].isToTheLeftOf(mHeroSlots[4]);
		mHeroSlots[4].isToTheLeftOf(mHeroSlots[5]);
		mHeroSlots[5].isToTheLeftOf(mHeroSlots[6]);
		mHeroSlots[6].isToTheLeftOf(mHeroSlots[7]);
		if (mHeroSlots[0].leftNavigationAdditionalInteraction == null) {
			mHeroSlots[0].leftNavigationAdditionalInteraction = rotateSelectorLeft;
		}
		if (mHeroSlots[7].rightNavigationAdditionalInteraction == null) {
			mHeroSlots[7].rightNavigationAdditionalInteraction = rotateSelectorRight;
		}
		mHeroSlots[1].upNavigation = mBuyButton;
		mHeroSlots[2].upNavigation = mBuyButton;
		mHeroSlots[3].upNavigation = mBuyButton;
		mHeroSlots[4].upNavigation = mBuyButton;
		mHeroSlots[5].upNavigation = mBuyButton;
		mHeroSlots[6].upNavigation = mBuyButton;
		mHeroSlots[7].upNavigation = mBuyButton;
	}

	public function resetHeaderLinks() {
		mScrollSkinsLeftButton.clearNavigationAndInteractions();
		mScrollSkinsRightButton.clearNavigationAndInteractions();
		mSkinVector[0].clearNavigationAndInteractions();
		mSkinVector[1].clearNavigationAndInteractions();
		mSkinVector[2].clearNavigationAndInteractions();
		mBuyButton.clearNavigationAndInteractions();
		mHeroSlots[0].clearNavigationAndInteractions();
		mHeroSlots[1].clearNavigationAndInteractions();
		mHeroSlots[2].clearNavigationAndInteractions();
		mHeroSlots[3].clearNavigationAndInteractions();
		mHeroSlots[4].clearNavigationAndInteractions();
		mHeroSlots[5].clearNavigationAndInteractions();
		mHeroSlots[6].clearNavigationAndInteractions();
		mHeroSlots[7].clearNavigationAndInteractions();
		mWeaponIcons3[0].clearNavigationAndInteractions();
		mWeaponIcons3[1].clearNavigationAndInteractions();
		mWeaponIcons3[2].clearNavigationAndInteractions();
		mWeaponIcons4[0].clearNavigationAndInteractions();
		mWeaponIcons4[1].clearNavigationAndInteractions();
		mWeaponIcons4[2].clearNavigationAndInteractions();
		mWeaponIcons4[3].clearNavigationAndInteractions();
	}

	public function setupUsableWeaponsMenuNavigations() {
		mWeaponIcons3[0].isToTheLeftOf(mWeaponIcons3[1]);
		mWeaponIcons3[1].isToTheLeftOf(mWeaponIcons3[2]);
		mWeaponIcons4[0].isToTheLeftOf(mWeaponIcons4[1]);
		mWeaponIcons4[1].isToTheLeftOf(mWeaponIcons4[2]);
		mWeaponIcons4[2].isToTheLeftOf(mWeaponIcons4[3]);
	}

	public function getDefaultMenuNavigationObject():UIObject {
		return mSkinVector[0];
	}
}
