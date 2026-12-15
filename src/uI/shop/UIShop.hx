package uI.shop;

import account.StoreServices;
import account.StoreServicesController;
import brain.assetRepository.AssetLoadingComponent;
import brain.assetRepository.SwfAsset;
import brain.clock.GameClock;
import brain.event.EventComponent;
import brain.logger.Logger;
import brain.sceneGraph.SceneGraphComponent;
import brain.uI.UIButton;
import brain.uI.UIRadioButton;
import brain.utils.MemoryTracker;
import brain.utils.TextUtil;
import brain.utils.TimeSpan;
import brain.workLoop.LogicalWorkComponent;
import collections.IMapIterator;
import collections.Map;
import dBGlobals.DBGlobal;
import facade.DBFacade;
import facade.Locale;
import gameMasterDictionary.GMHero;
import gameMasterDictionary.GMNpc;
import gameMasterDictionary.GMOffer;
import gameMasterDictionary.GMWeaponItem;
import town.TownHeader;
import uI.*;
import uI.equipPicker.HeroWithEquipPicker;
import uI.popup.DBUIPopup;
import flash.display.MovieClip;
import flash.events.Event;
import flash.text.TextField;

class UIShop {
	public static inline final WEAPON_LEVEL_DISPLAY_RANGE = (10 : UInt);

	static inline final SELECTED_TAB_SCALE:Float = 1.15;

	public static inline final SPECIAL_CATEGORY = "SPECIAL";

	public static inline final CHEST_CATEGORY = "CHEST";

	public static inline final KEY_CATEGORY = "KEY";

	public static inline final HERO_CATEGORY = "HERO";

	public static inline final WEAPON_CATEGORY = "WEAPON";

	public static inline final STUFF_CATEGORY = "STUFF";

	public static inline final PET_CATEGORY = "PET";

	public static inline final SKIN_CATEGORY = "SKIN";

	static inline final DEFAULT_CATEGORY = "SPECIAL";

	static inline final NUM_OFFERS_PER_PAGE = (6 : UInt);

	static inline final NUM_WEAPON_OFFERS_PER_PAGE = (3 : UInt);

	static inline final TEMPLATE_CLASSNAME = "shop_offer_template";

	static inline final KEY_TEMPLATE_CLASSNAME = "shop_offer_key_template";

	static inline final PREMIUM_TEMPLATE_CLASSNAME = "shop_offer_premium_template";

	static inline final NEW_WEAPONS_TEMPLATE_CLASSNAME = "shop_offer_weapon_template";

	static inline final DLC_TEMPLATE_CLASSNAME = "shop_offer_dlc_template";

	static inline final LIMITED_OFFER_REFRESH_TIME:Float = 60000;

	static final CATEGORIES:Vector<String> = Vector.ofArray(["SPECIAL", "CHEST", "KEY", "HERO", "STUFF", "WEAPON", "PET", "SKIN"]);

	static final CATEGORY_NAVIGATION_ORDER:Vector<String> = Vector.ofArray(["SPECIAL", "HERO", "SKIN", "WEAPON", "CHEST", "PET", "STUFF", "KEY"]);

	var mDBFacade:DBFacade;

	var mSceneGraphComponent:SceneGraphComponent;

	var mAssetLoadingComponent:AssetLoadingComponent;

	var mLogicalWorkComponent:LogicalWorkComponent;

	var mRoot:MovieClip;

	var mSwfAsset:SwfAsset;

	var mOfferTemplateClass:Dynamic;

	var mKeyOfferTemplateClass:Dynamic;

	var mPremiumOfferTemplateClass:Dynamic;

	var mWeaponOfferTemplateClass:Dynamic;

	var mDLCOfferTemplateClass:Dynamic;

	var mTownHeader:TownHeader;

	var mSelectedHero:GMHero;

	var mCurrentPage:UInt = (0 : UInt);

	var mCurrentTab:String;

	var mNextLimitedOfferRefreshTime:Float = Math.NaN;

	var mUIOffers:Vector<UIShopOffer>;

	var mEmptyOffers:Vector<MovieClip>;

	var mZeroOfferClip:MovieClip;

	var mCategorizedGMOffers:Map;

	var mFilteredGMOffers:Map;

	var mTabButtons:Map;

	var mPagination:UIPagingPanel;

	var mHeroWithEquipPicker:HeroWithEquipPicker;

	var mEventComponent:EventComponent;

	var mWeaponsLogicalWorkComponent:LogicalWorkComponent;

	var mWeaponTabEndDate:Date;

	var mSpecialCategoryButton:UIRadioButton;

	var mChestCategoryButton:UIRadioButton;

	var mKeyCategoryButton:UIRadioButton;

	var mHeroCategoryButton:UIRadioButton;

	var mSkinCategoryButton:UIRadioButton;

	var mStuffCategoryButton:UIRadioButton;

	var mWeaponCategoryButton:UIRadioButton;

	var mPetCategoryButton:UIRadioButton;

	var mIsActiveCallback:ASFunction;

	public function new(dbFacade:DBFacade, swfAsset:SwfAsset, rootClip:MovieClip, townHeader:TownHeader, isActiveCallback:ASFunction = null) {
		mDBFacade = dbFacade;
		mSwfAsset = swfAsset;
		mTownHeader = townHeader;
		mIsActiveCallback = isActiveCallback;
		mSceneGraphComponent = new SceneGraphComponent(mDBFacade, "UIShop");
		mAssetLoadingComponent = new AssetLoadingComponent(mDBFacade);
		mLogicalWorkComponent = new LogicalWorkComponent(mDBFacade, "UIShop");
		mEventComponent = new EventComponent(mDBFacade);
		mWeaponsLogicalWorkComponent = new LogicalWorkComponent(mDBFacade, "UIShop");
		mUIOffers = new Vector<UIShopOffer>();
		mEmptyOffers = new Vector<MovieClip>();
		mTabButtons = new Map();
		mFilteredGMOffers = new Map();
		this.processGMOffers();
		this.sortOffers();
		this.filterOffers();
		this.setupUI(rootClip);
		mNextLimitedOfferRefreshTime = GameClock.getWebServerTime();
	}

	public function regenerateOffers() {
		mDBFacade.regenerateGameMaster();
		this.processGMOffers();
		this.sortOffers();
		this.filterOffers();
		this.displayFilteredOffers();
	}

	public function destroy() {
		var _loc2_:UIRadioButton = null;
		cleanUpTodaysShopTimerUI();
		mWeaponsLogicalWorkComponent.destroy();
		mWeaponsLogicalWorkComponent = null;
		mLogicalWorkComponent.destroy();
		mDBFacade = null;
		mSwfAsset = null;
		var _loc1_ = ASCompat.reinterpretAs(mTabButtons.iterator(), IMapIterator);
		while (_loc1_.hasNext()) {
			_loc2_ = ASCompat.coerce(_loc1_.next(), brain.uI.UIRadioButton);
			_loc2_.destroy();
		}
		mTabButtons.clear();
		mTabButtons = null;
		mUIOffers = null;
		mEmptyOffers = null;
		mZeroOfferClip = null;
		mCategorizedGMOffers.clear();
		if (mFilteredGMOffers != null) {
			mFilteredGMOffers.clear();
		}
		mPagination.destroy();
		mHeroWithEquipPicker.destroy();
		mSceneGraphComponent.destroy();
		mAssetLoadingComponent.destroy();
		if (mEventComponent != null) {
			mEventComponent.destroy();
		}
		mTownHeader = null;
	}

	@:isVar public var root(get, never):MovieClip;

	public function get_root():MovieClip {
		return mRoot;
	}

	public function refresh(startAtCategoryTab:String = "") {
		var owned:Bool;
		var popup:DBUIPopup;
		mTownHeader.title = Locale.getString("SHOP_HEADER");
		if (!ASCompat.stringAsBool(mCurrentTab)) {
			mCurrentTab = "SPECIAL";
			mTownHeader.resetButtonLinks();
			setupMenuNavigation();
		} else {
			mTownHeader.resetButtonLinks();
			setupHeaderMenuNavigation();
		}
		if (startAtCategoryTab != "") {
			mCurrentTab = startAtCategoryTab;
			startAtCategoryTab = "";
		}
		mHeroWithEquipPicker.refresh(true);
		mSelectedHero = ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(mDBFacade.dbAccountInfo.activeAvatarInfo.avatarType),
			gameMasterDictionary.GMHero);
		owned = mDBFacade.dbAccountInfo.inventoryInfo.ownsItem(mSelectedHero.Id);
		this.heroSelected(mSelectedHero, owned);
		if (mDBFacade.gameClock.realTime >= mNextLimitedOfferRefreshTime && !mDBFacade.mInDailyReward) {
			mNextLimitedOfferRefreshTime = GameClock.getWebServerTime() + 60000;
			popup = new DBUIPopup(mDBFacade, "", Locale.getString("SHOP_UPDATING"), null, false);
			MemoryTracker.track(popup, "DBUIPopup - created in UIShop.refresh()");
			StoreServices.getLimitedOfferUsage(mDBFacade, null, function(param1:ASAny) {
				popup.destroy();
				showTab(mCurrentTab);
			}, function(param1:Error) {
				StoreServicesController.showErrorPopup(mDBFacade, param1);
			});
		} else {
			showTab(mCurrentTab);
		}
	}

	function processGMOffers() {
		var _loc6_:String = null;
		var _loc2_:Vector<GMOffer> = /*undefined*/ null;
		var _loc7_:GMOffer = null;
		var _loc4_:ASAny = null;
		var _loc5_ = (0 : UInt);
		mCategorizedGMOffers = new Map();
		final __ax4_iter_454 = CATEGORIES;
		if (checkNullIteratee(__ax4_iter_454))
			for (_tmp_ in __ax4_iter_454) {
				_loc6_ = _tmp_;
				mCategorizedGMOffers.add(_loc6_, new Vector<GMOffer>());
			}
		var _loc1_ = mDBFacade.gameMaster.Offers;
		var _loc3_ = (mCategorizedGMOffers.itemFor("SPECIAL") : Vector<GMOffer>);
		_loc5_ = (0 : UInt);
		while (_loc5_ < (_loc1_.length:UInt)) {
			_loc7_ = _loc1_[(_loc5_ : Int)];
			if (_loc7_.Location == "STORE") {
				if (!_loc7_.Gift) {
					_loc6_ = _loc7_.Tab;
					_loc2_ = (mCategorizedGMOffers.itemFor(_loc6_) : Vector<GMOffer>);
					if (_loc2_ != null) {
						_loc2_.push(_loc7_);
					} else {
						Logger.debug("Categoryoffers are null for category: " + _loc6_);
					}
					if (_loc7_.Special && _loc3_.indexOf(_loc7_) == -1) {
						_loc3_.push(_loc7_);
					}
				}
			}
			_loc5_++;
		}
	}

	function specialSortComparator(gmOfferA:GMOffer, gmOfferB:GMOffer):Int {
		var _loc4_ = gmOfferA.isOnSaleNow != null;
		var _loc3_ = gmOfferB.isOnSaleNow != null;
		if (_loc4_ && _loc3_) {
			return (gmOfferA.Id - gmOfferB.Id:Int);
		}
		if (_loc4_ && !_loc3_) {
			return -1;
		}
		if (_loc3_ && !_loc4_) {
			return 1;
		}
		if (gmOfferA.isNew && !gmOfferB.isNew) {
			return -1;
		}
		if (gmOfferB.isNew && !gmOfferA.isNew) {
			return 1;
		}
		return (gmOfferA.Id - gmOfferB.Id:Int);
	}

	function potionSortComparator(gmOfferA:GMOffer, gmOfferB:GMOffer):Int {
		return ASCompat.floatToInt(gmOfferA.Price - gmOfferB.Price);
	}

	function keySortComparator(gmOfferA:GMOffer, gmOfferB:GMOffer):Int {
		var _loc6_ = gmOfferA.Details[0];
		var _loc5_ = gmOfferB.Details[0];
		var _loc7_ = _loc6_.BasicKeys + _loc6_.UncommonKeys + _loc6_.RareKeys + _loc6_.LegendaryKeys;
		var _loc8_ = _loc5_.BasicKeys + _loc5_.UncommonKeys + _loc5_.RareKeys + _loc5_.LegendaryKeys;
		var _loc4_ = gmOfferA.isAvailableTime();
		var _loc3_ = gmOfferB.isAvailableTime();
		if (_loc4_ && !_loc3_) {
			return -1;
		}
		if (_loc3_ && !_loc4_) {
			return 1;
		}
		if (_loc7_ == _loc8_) {
			return ASCompat.floatToInt(gmOfferA.Price - gmOfferB.Price);
		}
		return (_loc7_ - _loc8_ : Int);
	}

	function weaponSortComparator(gmOfferA:GMOffer, gmOfferB:GMOffer):Int {
		if (gmOfferA.IsBundle && gmOfferB.IsBundle) {
			return ASCompat.floatToInt(gmOfferA.Price - gmOfferB.Price);
		}
		if (gmOfferA.IsBundle && !gmOfferB.IsBundle) {
			return -1;
		}
		if (gmOfferB.IsBundle && !gmOfferA.IsBundle) {
			return 1;
		}
		var _loc4_ = gmOfferA.Details[0];
		var _loc3_ = gmOfferB.Details[0];
		var _loc6_ = ASCompat.coerce(mDBFacade.gameMaster.weaponItemById.itemFor(_loc4_.WeaponId), gameMasterDictionary.GMWeaponItem);
		var _loc7_ = ASCompat.coerce(mDBFacade.gameMaster.weaponItemById.itemFor(_loc3_.WeaponId), gameMasterDictionary.GMWeaponItem);
		var _loc5_ = GMWeaponItem.ALL_WEAPON_SORT.indexOf(_loc6_.MasterType);
		var _loc8_ = GMWeaponItem.ALL_WEAPON_SORT.indexOf(_loc7_.MasterType);
		if (_loc5_ == -1) {
			Logger.error("Mastertype not found: " + _loc6_.MasterType);
		}
		if (_loc8_ == -1) {
			Logger.error("Mastertype not found: " + _loc7_.MasterType);
		}
		if (gmOfferA.Details[0].Level == gmOfferB.Details[0].Level) {
			return _loc5_ - _loc8_;
		}
		return (gmOfferA.Details[0].Level - gmOfferB.Details[0].Level:Int);
	}

	function sortOffers() {
		var _loc4_ = (mCategorizedGMOffers.itemFor("WEAPON") : Vector<GMOffer>);
		ASCompat.ASVector.sort(_loc4_, weaponSortComparator);
		var _loc2_ = (mCategorizedGMOffers.itemFor("KEY") : Vector<GMOffer>);
		ASCompat.ASVector.sort(_loc2_, keySortComparator);
		var _loc3_ = (mCategorizedGMOffers.itemFor("STUFF") : Vector<GMOffer>);
		ASCompat.ASVector.sort(_loc3_, potionSortComparator);
		var _loc1_ = (mCategorizedGMOffers.itemFor("SPECIAL") : Vector<GMOffer>);
		ASCompat.ASVector.sort(_loc1_, specialSortComparator);
	}

	function setupUI(rootClip:MovieClip) {
		var group:String;
		var tabButton:UIRadioButton;
		var iter:IMapIterator;
		var weaponTooltipClass:Dynamic;
		var heroTooltipClass:Dynamic;
		mRoot = rootClip;
		mPagination = new UIPagingPanel(mDBFacade, (0 : UInt), ASCompat.coerce((mRoot : ASAny).pagination, flash.display.MovieClip),
			mSwfAsset.getClass("pagination_button"), this.setCurrentPage);
		MemoryTracker.track(mPagination, "UIPagingPanel - created in UIShop.setupUI()");
		ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer, "visible", false);
		group = "UIShopTabGroup";
		mSpecialCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_special, flash.display.MovieClip), group);
		mChestCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_chests, flash.display.MovieClip), group);
		mKeyCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_keys, flash.display.MovieClip), group);
		mHeroCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_heroes, flash.display.MovieClip), group);
		mSkinCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_skins, flash.display.MovieClip), group);
		mStuffCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_stuff, flash.display.MovieClip), group);
		mWeaponCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_melee, flash.display.MovieClip), group);
		mPetCategoryButton = new UIRadioButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).tab_pets, flash.display.MovieClip), group);
		mTabButtons.add("SPECIAL", mSpecialCategoryButton);
		mTabButtons.add("CHEST", mChestCategoryButton);
		mTabButtons.add("KEY", mKeyCategoryButton);
		mTabButtons.add("HERO", mHeroCategoryButton);
		mTabButtons.add("SKIN", mSkinCategoryButton);
		mTabButtons.add("STUFF", mStuffCategoryButton);
		mTabButtons.add("WEAPON", mWeaponCategoryButton);
		mTabButtons.add("PET", mPetCategoryButton);
		iter = ASCompat.reinterpretAs(mTabButtons.iterator(), IMapIterator);
		while (iter.hasNext()) {
			tabButton = ASCompat.coerce(iter.next(), brain.uI.UIRadioButton);
			Locale.setText(ASCompat.coerce((tabButton.root : ASAny).new_label, flash.text.TextField), "SHOP_NEW");
			ASCompat.setProperty((tabButton.root : ASAny).new_label, "visible", this.categoryHasAnyNewOffers(iter.key));
			ASCompat.setProperty(tabButton.root, "category", iter.key);
			tabButton.releaseCallbackThis = function(param1:UIButton) {
				showTab((param1.root : ASAny).category);
			};
			tabButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
			tabButton.selectedFilter = DBGlobal.UI_SELECTED_FILTER;
		}
		mEmptyOffers.push(ASCompat.coerce((mRoot : ASAny).shop_empty_slot_0, flash.display.MovieClip));
		mEmptyOffers.push(ASCompat.coerce((mRoot : ASAny).shop_empty_slot_1, flash.display.MovieClip));
		mEmptyOffers.push(ASCompat.coerce((mRoot : ASAny).shop_empty_slot_2, flash.display.MovieClip));
		mEmptyOffers.push(ASCompat.coerce((mRoot : ASAny).shop_empty_slot_3, flash.display.MovieClip));
		mEmptyOffers.push(ASCompat.coerce((mRoot : ASAny).shop_empty_slot_4, flash.display.MovieClip));
		mEmptyOffers.push(ASCompat.coerce((mRoot : ASAny).shop_empty_slot_5, flash.display.MovieClip));
		mOfferTemplateClass = mSwfAsset.getClass("shop_offer_template");
		mKeyOfferTemplateClass = mSwfAsset.getClass("shop_offer_key_template");
		mPremiumOfferTemplateClass = mSwfAsset.getClass("shop_offer_premium_template");
		mDLCOfferTemplateClass = mSwfAsset.getClass("shop_offer_dlc_template");
		mWeaponOfferTemplateClass = mSwfAsset.getClass("shop_offer_weapon_template");
		weaponTooltipClass = mSwfAsset.getClass("DR_weapon_tooltip");
		heroTooltipClass = mSwfAsset.getClass("avatar_tooltip");
		mHeroWithEquipPicker = new HeroWithEquipPicker(mDBFacade, ASCompat.coerce((mRoot : ASAny).hero_picker, flash.display.MovieClip), weaponTooltipClass,
			heroTooltipClass, heroSelected, null, null, null, null, false, true, mIsActiveCallback);
		mEventComponent.addListener("DB_ACCOUNT_INFO_RESPONSE", accountInfoUpdated);
	}

	function accountInfoUpdated(evt:Event) {
		if (mIsActiveCallback == null || ASCompat.toBool(mIsActiveCallback())) {
			refresh();
		}
	}

	public function animateEntry() {
		if (mDBFacade.featureFlags.getFlagValue("want-town-animations")) {
			mTownHeader.rootMovieClip.visible = false;
			mLogicalWorkComponent.doLater(0.20833333333333334, function(param1:GameClock) {
				mTownHeader.animateHeader();
			});
			mHeroWithEquipPicker.visible = false;
			mLogicalWorkComponent.doLater(0.5, function(param1:GameClock) {
				UITownTweens.footerTweenSequence(mHeroWithEquipPicker.root, mDBFacade);
			});
		}
	}

	function numOffersInCurrentCategory():UInt {
		var _loc1_ = (mFilteredGMOffers.itemFor(mCurrentTab) : Vector<GMOffer>);
		if (_loc1_ != null) {
			return (_loc1_.length : UInt);
		}
		return (0 : UInt);
	}

	function numPagesInCurrentCategory():UInt {
		var _loc1_ = (1 : UInt);
		if (mCurrentTab == "WEAPON") {
			return (Math.ceil(numOffersInCurrentCategory() / 3) : UInt);
		}
		return (Math.ceil(numOffersInCurrentCategory() / 6) : UInt);
	}

	function displayCategoryPage() {
		var gmOffer:GMOffer = null;
		var uiShopOffer:UIShopOffer;
		var onscreenIndex:UInt;
		var emptyOffer:MovieClip;
		var chargeTooltipClass:Dynamic;
		var weaponDescTooltipClass:Dynamic;
		var numOffersPerPage:UInt;
		var startIndex:UInt;
		var templateClass:Dynamic;
		var successCallback:ASFunction;
		var categoryOffers = (mFilteredGMOffers.itemFor(mCurrentTab) : Vector<GMOffer>);
		var i = (0 : UInt);
		while (i < 6) {
			if (i < (mUIOffers.length:UInt)) {
				uiShopOffer = mUIOffers[(i : Int)];
				uiShopOffer.detach();
				uiShopOffer.destroy();
			}
			mEmptyOffers[(i : Int)].visible = false;
			i = i + 1;
		}
		mUIOffers.length = 0;
		ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer, "visible", false);
		cleanUpTodaysShopTimerUI();
		if (mZeroOfferClip != null) {
			mEmptyOffers[1].parent.removeChild(mZeroOfferClip);
			mZeroOfferClip = null;
		}
		if (categoryOffers.length == 0) {
			emptyOffer = mEmptyOffers[1];
			mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/UI/db_UI_town.swf"), function(param1:SwfAsset) {
				var _loc2_ = param1.getClass("shop_offer_inventory_empty");
				mZeroOfferClip = ASCompat.dynamicAs(ASCompat.createInstance(_loc2_, []), MovieClip);
				emptyOffer.parent.addChild(mZeroOfferClip);
				mZeroOfferClip.x = emptyOffer.x;
				mZeroOfferClip.y = emptyOffer.y;
				mZeroOfferClip.scaleX = mZeroOfferClip.scaleY = DBGlobal.UI_16_TO_9_PORT_OBJECT_SCALE;
				Locale.setText(ASCompat.coerce((mZeroOfferClip : ASAny).title, flash.text.TextField), "ZERO_OFFER_TITLE");
				Locale.setText(ASCompat.coerce((mZeroOfferClip : ASAny).description, flash.text.TextField), "ZERO_OFFER_DESCRIPTION");
			});
			setupUIShopOfferNavigationLinks();
			return;
		}
		chargeTooltipClass = mSwfAsset.getClass("DR_charge_tooltip");
		weaponDescTooltipClass = mSwfAsset.getClass("weapon_desc_tooltip");
		numOffersPerPage = (mCurrentTab == "WEAPON" ? (3 : UInt) : (6 : UInt) : UInt);
		startIndex = mCurrentPage * numOffersPerPage;
		i = startIndex;
		while (i < startIndex + numOffersPerPage) {
			if (i >= (categoryOffers.length : UInt)) {
				break;
			}
			gmOffer = categoryOffers[(i : Int)];
			onscreenIndex = i % numOffersPerPage;
			if (gmOffer.CurrencyType == GMOffer.PREMIUM_CURRENCY && ASCompat.floatAsBool(gmOffer.Price)) {
				templateClass = mPremiumOfferTemplateClass;
			} else if (gmOffer.CurrencyType == GMOffer.DLC_CURRENCY) {
				templateClass = mDLCOfferTemplateClass;
			} else {
				templateClass = mOfferTemplateClass;
			}
			templateClass = gmOffer.Tab == "KEY" || gmOffer.Tab == "CHEST" ? mKeyOfferTemplateClass : templateClass;
			templateClass = gmOffer.Tab == "WEAPON" ? mWeaponOfferTemplateClass : templateClass;
			if (gmOffer.Details[0].ChestId != 0) {
				uiShopOffer = new UIChestOffer(mDBFacade, templateClass, this.mHeroWithEquipPicker.currentlySelectedAvatarInfo, chestRevealResponse);
			} else if (gmOffer.IsBundle) {
				uiShopOffer = new UIShopBundleOffer(mDBFacade, templateClass);
			} else if (gmOffer.Details[0].WeaponId != 0) {
				uiShopOffer = new UIShopWeaponOffer(mDBFacade, templateClass, weaponDescTooltipClass, chargeTooltipClass);
				cast(uiShopOffer, UIShopWeaponOffer).setRolloverCallbacks(onWeaponRollOver, onWeaponRollOut);
			} else if (gmOffer.Details[0].HeroId != 0) {
				successCallback = function(param1:UInt):ASFunction {
					var heroId = param1;
					return function() {
						if (mDBFacade == null) {
							return;
						}
						var _loc1_ = ASCompat.coerce(mDBFacade.gameMaster.heroById.itemFor(heroId), gameMasterDictionary.GMHero);
						if (_loc1_ == null) {
							return;
						}
						UIBragFeedPost.buyHeroSuccess(mTownHeader, _loc1_, mDBFacade, mAssetLoadingComponent);
					};
				};
				uiShopOffer = new UIShopHeroOffer(mDBFacade, templateClass, ASCompat.coerceFunction(successCallback(gmOffer.Details[0].HeroId)));
			} else if (gmOffer.Details[0].PetId != 0) {
				successCallback = function(param1:UInt):ASFunction {
					var petId = param1;
					return function() {
						if (mDBFacade == null) {
							return;
						}
						var _loc1_ = ASCompat.coerce(mDBFacade.gameMaster.npcById.itemFor(petId), gameMasterDictionary.GMNpc);
						if (_loc1_ == null) {
							return;
						}
						UIBragFeedPost.buyPetSuccess(_loc1_, mDBFacade, mAssetLoadingComponent);
					};
				};
				uiShopOffer = new UIShopPetOffer(mDBFacade, templateClass, ASCompat.coerceFunction(successCallback(gmOffer.Details[0].PetId)));
			} else if (gmOffer.Details[0].SkinId != 0) {
				successCallback = function(param1:UInt):ASFunction {
					var skinId = param1;
					return function() {
						if (mDBFacade == null) {
							return;
						}
						var _loc1_ = mDBFacade.gameMaster.getSkinByType(skinId);
						if (_loc1_ == null) {
							return;
						}
						UIBragFeedPost.buySkinSuccess(_loc1_, mDBFacade, mAssetLoadingComponent);
					};
				};
				uiShopOffer = new UIShopSkinOffer(mDBFacade, templateClass, ASCompat.coerceFunction(successCallback(gmOffer.Details[0].SkinId)));
			} else {
				uiShopOffer = new UIShopOffer(mDBFacade, templateClass);
			}
			emptyOffer = mEmptyOffers[(onscreenIndex : Int)];
			emptyOffer.parent.addChild(uiShopOffer.root);
			uiShopOffer.root.x = emptyOffer.x;
			uiShopOffer.root.y = emptyOffer.y;
			mUIOffers[(onscreenIndex : Int)] = uiShopOffer;
			uiShopOffer.showOffer(gmOffer, mSelectedHero);
			uiShopOffer.root.visible = true;
			uiShopOffer.root.scaleX = uiShopOffer.root.scaleY = DBGlobal.UI_16_TO_9_PORT_OBJECT_SCALE;
			mEmptyOffers[(onscreenIndex : Int)].visible = false;
			if (mCurrentTab == "WEAPON") {
				uiShopOffer.root.y += 72;
			}
			i = i + 1;
		}
		if (mCurrentTab == "WEAPON") {
			ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer, "visible", true);
			createTodaysShopTimerUI(gmOffer);
		}
		resetUIShopCategoriesNavigationLinks();
		setupUIShopOfferNavigationLinks();
	}

	function createTodaysShopTimerUI(gmOffer:GMOffer) {
		Locale.setText(ASCompat.coerce((mRoot : ASAny).UI_town_shop_timer.offer_title, flash.text.TextField), "TODAYS_WEAPONS");
		TextUtil.setText(ASCompat.coerce((mRoot : ASAny).UI_town_shop_timer.label_date, flash.text.TextField), getDate(), 1.55);
		TextUtil.fitToField(ASCompat.coerce((mRoot : ASAny).UI_town_shop_timer.label_date, flash.text.TextField));
		if (gmOffer != null) {
			ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer.label_timer, "visible", true);
			ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer.label_remaining, "visible", true);
			Locale.setText(ASCompat.coerce((mRoot : ASAny).UI_town_shop_timer.label_remaining, flash.text.TextField), "TODAYS_WEAPONS_REMAINING", null, 1.55);
			TextUtil.fitToField(ASCompat.coerce((mRoot : ASAny).UI_town_shop_timer.label_remaining, flash.text.TextField));
			mWeaponTabEndDate = gmOffer.EndDate;
			if (mWeaponTabEndDate == null) {
				ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer.label_timer, "visible", false);
				ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer.label_remaining, "visible", false);
			}
			showRemainingTimeText();
			mWeaponsLogicalWorkComponent.doEverySeconds(1, updateRemainingTimeText);
		} else {
			ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer.label_timer, "visible", false);
			ASCompat.setProperty((mRoot : ASAny).UI_town_shop_timer.label_remaining, "visible", false);
			cleanUpTodaysShopTimerUI();
		}
	}

	function cleanUpTodaysShopTimerUI() {
		mWeaponsLogicalWorkComponent.clear();
	}

	function updateRemainingTimeText(clock:GameClock = null) {
		if (showRemainingTimeText()) {
			regenerateOffers();
		}
	}

	function showRemainingTimeText():Bool {
		var _loc5_:TimeSpan = null;
		var _loc1_:String = null;
		var _loc3_:String = null;
		var _loc2_:String = null;
		if (mWeaponTabEndDate == null) {
			return false;
		}
		var _loc4_ = GameClock.getWebServerDate();
		if (ASCompat.ASDate.getTime(_loc4_) > ASCompat.ASDate.getTime(mWeaponTabEndDate)) {
			setCountdownText("00:00:00");
			return true;
		}
		_loc5_ = new TimeSpan(ASCompat.ASDate.getTime(mWeaponTabEndDate) - ASCompat.ASDate.getTime(_loc4_));
		_loc1_ = Std.string(_loc5_.hours);
		if (_loc1_.length == 1) {
			_loc1_ = "0" + _loc1_;
		}
		_loc3_ = Std.string(_loc5_.minutes);
		if (_loc3_.length == 1) {
			_loc3_ = "0" + _loc3_;
		}
		_loc2_ = Std.string(_loc5_.seconds);
		if (_loc2_.length == 1) {
			_loc2_ = "0" + _loc2_;
		}
		setCountdownText(_loc1_ + ":" + _loc3_ + ":" + _loc2_);
		return false;
	}

	function setCountdownText(text:String) {
		var _loc2_ = ASCompat.coerce((mRoot : ASAny).UI_town_shop_timer.label_timer, flash.text.TextField);
		var _loc3_ = ASCompat.coerce((mRoot : ASAny).UI_town_shop_timer.label_remaining, flash.text.TextField);
		TextUtil.setText(_loc2_, text, 1.18);
		TextUtil.fitToField(_loc2_);
		_loc2_.y = _loc3_.y + _loc3_.getLineMetrics(0).ascent - _loc2_.getLineMetrics(0).ascent;
	}

	function chestRevealResponse(obj:ASObject) {}

	function getDate():String {
		var _loc4_:String = null;
		var _loc2_:String = null;
		var _loc5_ = GameClock.getWebServerDate();
		var _loc3_ = Std.string(_loc5_.getFullYear());
		switch (_loc5_.getDay()) {
			case 0:
				_loc4_ = "Sunday";

			case 1:
				_loc4_ = "Monday";

			case 2:
				_loc4_ = "Tuesday";

			case 3:
				_loc4_ = "Wednesday";

			case 4:
				_loc4_ = "Thursday";

			case 5:
				_loc4_ = "Friday";

			case 6:
				_loc4_ = "Saturday";
		}
		switch (_loc5_.getMonth()) {
			case 0:
				_loc2_ = "January";

			case 1:
				_loc2_ = "February";

			case 2:
				_loc2_ = "March";

			case 3:
				_loc2_ = "April";

			case 4:
				_loc2_ = "May";

			case 5:
				_loc2_ = "June";

			case 6:
				_loc2_ = "July";

			case 7:
				_loc2_ = "August";

			case 8:
				_loc2_ = "September";

			case 9:
				_loc2_ = "October";

			case 10:
				_loc2_ = "November";

			case 11:
				_loc2_ = "December";
		}
		var _loc1_ = Std.string(_loc5_.getDate());
		return _loc4_ + " " + _loc2_.substr(0, 3) + " " + _loc1_;
	}

	function onWeaponRollOver(gmWeaponItem:GMWeaponItem, power:UInt) {
		mHeroWithEquipPicker.showWeaponComparison(gmWeaponItem, power);
	}

	function onWeaponRollOut(gmWeaponItem:GMWeaponItem, power:UInt) {
		mHeroWithEquipPicker.hideWeaponComparison();
	}

	public function showTab(category:String, page:UInt = (0 : UInt)) {
		var _loc3_:UIRadioButton = null;
		mCurrentTab = category;
		var _loc4_ = ASCompat.reinterpretAs(mTabButtons.iterator(), IMapIterator);
		while (_loc4_.hasNext()) {
			_loc3_ = ASCompat.coerce(_loc4_.next(), brain.uI.UIRadioButton);
			_loc3_.enabled = true;
		}
		_loc3_ = ASCompat.coerce(mTabButtons.itemFor(mCurrentTab), brain.uI.UIRadioButton);
		_loc3_.selected = true;
		_loc3_.enabled = false;
		_loc3_.label.visible = true;
		if (mCurrentTab == "WEAPON") {
			page = this.firstWeaponPageForActiveHero();
		}
		this.refreshPagination(page);
		mDBFacade.metrics.log("ShopDisplay", {
			"category": mCurrentTab,
			"page": mCurrentPage
		});
		displayCategoryPage();
	}

	public function showPreviousCategory() {
		showAdjacentCategory(-1);
	}

	public function showNextCategory() {
		showAdjacentCategory(1);
	}

	function showAdjacentCategory(direction:Int) {
		var _loc2_:UIButton = null;
		var _loc4_ = CATEGORY_NAVIGATION_ORDER.indexOf(mCurrentTab);
		if (_loc4_ < 0) {
			return;
		}
		var _loc3_ = (_loc4_ + direction + CATEGORY_NAVIGATION_ORDER.length) % CATEGORY_NAVIGATION_ORDER.length;
		showTab(CATEGORY_NAVIGATION_ORDER[_loc3_]);
		if (mUIOffers.length > 0) {
			_loc2_ = mUIOffers[0].getPrimaryBuyButton();
			if (_loc2_ != null && _loc2_.canBeFocused()) {
				mDBFacade.menuNavigationController.setFocusedUiObject(_loc2_);
			}
		}
	}

	function firstWeaponPageForActiveHero():UInt {
		var _loc1_ = (0 : UInt);
		var _loc5_:Vector<GMOffer> = /*undefined*/ null;
		var _loc3_ = (0 : UInt);
		var _loc6_ = (0 : UInt);
		var _loc8_:GMOffer = null;
		var _loc2_:GMWeaponItem = null;
		var _loc7_ = (0 : UInt);
		var _loc4_ = mSelectedHero != null ? mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mSelectedHero.Id) : null;
		if (_loc4_ != null) {
			_loc1_ = _loc4_.levelForWeaponComparison;
			_loc5_ = (mFilteredGMOffers.itemFor(mCurrentTab) : Vector<GMOffer>);
			_loc3_ = (mCurrentTab == "WEAPON" ? (3 : UInt) : (6 : UInt) : UInt);
			_loc6_ = (0 : UInt);
			while (_loc6_ < (_loc5_.length:UInt)) {
				_loc8_ = _loc5_[(_loc6_ : Int)];
				if (_loc8_.Details[0].WeaponId != 0) {
					_loc2_ = ASCompat.coerce(mDBFacade.gameMaster.weaponItemById.itemFor(_loc8_.Details[0].WeaponId), gameMasterDictionary.GMWeaponItem);
					_loc7_ = (Math.floor(_loc6_ / _loc3_) : UInt);
					if (_loc8_.Details[0].Level >= _loc1_) {
						return _loc7_;
					}
					return (0 : UInt);
				}
				_loc6_++;
			}
		}
		return _loc7_;
	}

	function refreshPagination(page:UInt) {
		var _loc2_ = this.numPagesInCurrentCategory();
		mPagination.currentPage = mCurrentPage = (ASCompat.floatToInt(_loc2_ != 0 ? (ASCompat.floatToInt(Math.min((_loc2_ : Float) - 1,
			page)) : UInt) : (0 : UInt)) : UInt);
		mPagination.numPages = _loc2_;
		mPagination.visible = _loc2_ > 1;
	}

	function setCurrentPage(page:UInt) {
		this.refreshPagination(page);
		mDBFacade.metrics.log("ShopDisplay", {
			"category": mCurrentTab,
			"page": mCurrentPage
		});
		displayCategoryPage();
	}

	public function jumpToOffer(offerId:UInt):Bool {
		var _loc6_ = ASCompat.coerce(mDBFacade.gameMaster.offerById.itemFor(offerId), gameMasterDictionary.GMOffer);
		if (_loc6_ == null) {
			return false;
		}
		var _loc5_ = _loc6_.Tab;
		var _loc2_ = (mFilteredGMOffers.itemFor(_loc5_) : Vector<GMOffer>);
		var _loc3_ = _loc2_.indexOf(_loc6_);
		if (_loc3_ == -1) {
			return false;
		}
		var _loc4_ = (Math.floor(_loc3_ / 6) : UInt);
		this.showTab(_loc5_, _loc4_);
		return true;
	}

	function categoryHasAnyNewOffers(category:String):Bool {
		var _loc2_:GMOffer = null;
		var _loc3_ = (mFilteredGMOffers.itemFor(category) : Vector<GMOffer>);
		if (_loc3_ == null) {
			Logger.error("invalid category: " + category);
		}
		if (checkNullIteratee(_loc3_))
			for (_tmp_ in _loc3_) {
				_loc2_ = _tmp_;
				if (_loc2_.isNew) {
					return true;
				}
			}
		return false;
	}

	function filterOffers() {
		var __ax4_iter_456:ASAny;
		var _loc9_:String = null;
		var _loc1_:Vector<GMOffer> = /*undefined*/ null;
		var _loc2_:GMOffer = null;
		var _loc7_ = (0 : UInt);
		var _loc8_ = (0 : UInt);
		var _loc10_ = (0 : UInt);
		var _loc6_ = (0 : UInt);
		var _loc4_:String = null;
		var _loc3_ = (0 : UInt);
		var _loc5_ = mSelectedHero != null ? mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mSelectedHero.Id) : null;
		mFilteredGMOffers.clear();
		final __ax4_iter_455 = CATEGORIES;
		if (checkNullIteratee(__ax4_iter_455))
			for (_tmp_ in __ax4_iter_455) {
				_loc9_ = _tmp_;
				_loc1_ = new Vector<GMOffer>();
				mFilteredGMOffers.add(_loc9_, _loc1_);
				__ax4_iter_456 = mCategorizedGMOffers.itemFor(_loc9_);
				if (checkNullIteratee(__ax4_iter_456))
					for (_tmp_ in __ax4_iter_456) {
						_loc2_ = ASCompat.coerce(_tmp_, gameMasterDictionary.GMOffer);
						if (_loc2_.SaleTargetOffer == null) {
							if (!_loc2_.IsCoinAltOffer) {
								if (!(_loc9_ == "SPECIAL" && StoreServicesController.alreadyOwns(mDBFacade, _loc2_))) {
									if (!(_loc2_.IsBundle && StoreServicesController.alreadyOwns(mDBFacade, _loc2_))) {
										if (mSelectedHero != null) {
											_loc10_ = StoreServicesController.requiredHeroForWeapon(mDBFacade, _loc2_);
											if (_loc10_ != 0 && _loc10_ != mSelectedHero.Id) {
												continue;
											}
											_loc6_ = StoreServicesController.getOfferLevelReq(mDBFacade, _loc2_);
											_loc3_ = (ASCompat.toInt(_loc5_ != null ? _loc5_.levelForWeaponComparison : 1) : UInt);
											_loc4_ = StoreServicesController.getWeaponMasterType(mDBFacade, _loc2_);
											if (ASCompat.stringAsBool(_loc4_) && !mSelectedHero.AllowedWeapons.hasKey(_loc4_)) {
												continue;
											}
										}
										_loc7_ = StoreServicesController.getHeroId(mDBFacade, _loc2_);
										if (!(_loc7_ != 0 && mDBFacade.dbAccountInfo.inventoryInfo.ownsItem(_loc7_))) {
											_loc8_ = StoreServicesController.getSkinId(mDBFacade, _loc2_);
											if (!(_loc8_ != 0 && mDBFacade.dbAccountInfo.inventoryInfo.ownsItem(_loc8_))) {
												_loc1_.push(_loc2_);
											}
										}
									}
								}
							}
						}
					}
			}
	}

	function heroSelected(gmHero:GMHero, owned:Bool) {
		mSelectedHero = gmHero;
		this.filterOffers();
		this.displayFilteredOffers();
	}

	function displayFilteredOffers() {
		this.refreshPagination(mCurrentTab == "WEAPON" ? this.firstWeaponPageForActiveHero() : mCurrentPage);
		this.displayCategoryPage();
	}

	public function processChosenAvatar() {
		var _loc1_ = mHeroWithEquipPicker.currentlySelectedHero.Id;
		if (mDBFacade.dbAccountInfo.activeAvatarInfo.gmHero.Id != _loc1_) {
			mDBFacade.dbAccountInfo.changeActiveAvatarRPC(_loc1_);
		}
	}

	function setupMenuNavigation() {
		setupHeaderMenuNavigation();
		setupShopCategoryNavigation();
	}

	function setupHeaderMenuNavigation() {
		mTownHeader.setupButtonLinks();
		mSpecialCategoryButton.upNavigation = mTownHeader.addCoinButton;
		mHeroCategoryButton.upNavigation = mTownHeader.addCoinButton;
		mSkinCategoryButton.upNavigation = mTownHeader.addCoinButton;
		mTownHeader.addCoinButton.isAbove(mWeaponCategoryButton);
		mChestCategoryButton.upNavigation = mTownHeader.addGemButton;
		mTownHeader.addGemButton.isAbove(mPetCategoryButton);
		mStuffCategoryButton.upNavigation = mTownHeader.addGemButton;
		mTownHeader.closeButton.isAbove(mKeyCategoryButton);
	}

	function setupShopCategoryNavigation() {
		mSpecialCategoryButton.isToTheLeftOf(mHeroCategoryButton);
		mHeroCategoryButton.isToTheLeftOf(mSkinCategoryButton);
		mSkinCategoryButton.isToTheLeftOf(mWeaponCategoryButton);
		mWeaponCategoryButton.isToTheLeftOf(mChestCategoryButton);
		mChestCategoryButton.isToTheLeftOf(mPetCategoryButton);
		mPetCategoryButton.isToTheLeftOf(mStuffCategoryButton);
		mStuffCategoryButton.isToTheLeftOf(mKeyCategoryButton);
	}

	public function setupUIShopOfferNavigationLinks() {
		var _loc2_ = 0;
		var _loc1_ = 0;
		resetUIShopCategoriesNavigationLinks();
		setShopFocusedObjectAfterRefreshing();
		if (numOffersInCurrentCategory() <= 0) {
			getNextTabButton(mCurrentTab).downNavigation = mHeroWithEquipPicker.getFirstHeroSlotUIObject();
			mHeroWithEquipPicker.resetHeroWithEquipPickerMenuNavigation();
			mHeroWithEquipPicker.setupHeroWithEquipPickerMenuNavigation(getNextTabButton(mCurrentTab));
			return;
		}
		mHeroWithEquipPicker.resetHeroWithEquipPickerMenuNavigation();
		mHeroWithEquipPicker.setupHeroWithEquipPickerMenuNavigation(mUIOffers[0]);
		mSpecialCategoryButton.downNavigation = mUIOffers[0];
		mHeroCategoryButton.downNavigation = mUIOffers[0];
		mSkinCategoryButton.downNavigation = mUIOffers[0];
		mWeaponCategoryButton.downNavigation = mUIOffers[0];
		mChestCategoryButton.downNavigation = mUIOffers[0];
		mPetCategoryButton.downNavigation = mUIOffers[0];
		mStuffCategoryButton.downNavigation = mUIOffers[0];
		mKeyCategoryButton.downNavigation = mUIOffers[0];
		_loc2_ = 0;
		while (_loc2_ < mUIOffers.length) {
			if (mUIOffers[_loc2_].mBuyButton.visible) {
				mUIOffers[_loc2_].isAbove(mUIOffers[_loc2_].mBuyButton);
				if (_loc2_ > 0) {
					mUIOffers[_loc2_].mBuyButton.leftNavigation = mUIOffers[_loc2_ - 1].mBuyButton;
				}
				if (_loc2_ + 1 < mUIOffers.length) {
					mUIOffers[_loc2_].mBuyButton.rightNavigation = mUIOffers[_loc2_ + 1].mBuyButton;
				}
				if (_loc2_ + 3 < mUIOffers.length) {
					mUIOffers[_loc2_].mBuyButton.downNavigation = mUIOffers[_loc2_ + 3].mBuyButton;
				} else {
					mUIOffers[_loc2_].mBuyButton.downNavigation = mHeroWithEquipPicker.getFirstHeroSlotUIObject();
				}
				if (_loc2_ + 1 == mUIOffers.length) {
					mUIOffers[_loc2_].mBuyButton.downNavigation = mHeroWithEquipPicker.getFirstHeroSlotUIObject();
					mHeroWithEquipPicker.resetHeroWithEquipPickerMenuNavigation();
					mHeroWithEquipPicker.setupHeroWithEquipPickerMenuNavigation(mUIOffers[_loc2_]);
				}
			} else if (mUIOffers[_loc2_].mBuyButtonTimerBasedSale.visible) {
				if (mCurrentTab == "WEAPON") {
					mUIOffers[_loc2_].isAbove(mUIOffers[_loc2_].mBuyButtonTimerBasedSale);
					if (_loc2_ > 0) {
						mUIOffers[_loc2_].mBuyButtonTimerBasedSale.leftNavigation = mUIOffers[_loc2_ - 1].mBuyButtonTimerBasedSale;
					}
					if (_loc2_ + 1 < mUIOffers.length) {
						mUIOffers[_loc2_].mBuyButtonTimerBasedSale.rightNavigation = mUIOffers[_loc2_ + 1].mBuyButtonTimerBasedSale;
					}
					if (_loc2_ == mUIOffers.length - 1) {
						if (mCurrentPage == 0 && mPagination.numPages > 1) {
							mUIOffers[_loc2_].mBuyButtonTimerBasedSale.downNavigation = mPagination.getPageButton((mPagination.numPages - 1:Int));
						} else if (mPagination.numPages > 1) {
							mUIOffers[_loc2_].mBuyButtonTimerBasedSale.downNavigation = mPagination.getPageButton((mCurrentPage - 1 : Int));
						}
					}
				} else {
					mUIOffers[_loc2_].isAbove(mUIOffers[_loc2_].mBuyButtonTimerBasedSale);
					if (_loc2_ > 0) {
						mUIOffers[_loc2_].mBuyButtonTimerBasedSale.leftNavigation = mUIOffers[_loc2_ - 1].mBuyButtonTimerBasedSale;
					}
					if (_loc2_ + 1 < mUIOffers.length) {
						mUIOffers[_loc2_].mBuyButtonTimerBasedSale.rightNavigation = mUIOffers[_loc2_ + 1].mBuyButtonTimerBasedSale;
					}
				}
			}
			if (_loc2_ < 3) {
				mUIOffers[_loc2_].upNavigation = getNextTabButton(mCurrentTab);
			}
			if (_loc2_ + 1 < mUIOffers.length) {
				mUIOffers[_loc2_].isToTheLeftOf(mUIOffers[_loc2_ + 1]);
			}
			if (_loc2_ + 3 < mUIOffers.length) {
				mUIOffers[_loc2_ + 3].upNavigation = mUIOffers[_loc2_];
			}
			_loc2_++;
		}
		if (mPagination.numPages > 1) {
			_loc1_ = 0;
			while ((_loc1_ : UInt) < numPagesInCurrentCategory()) {
				if (_loc1_ > 0) {
					mPagination.getPageButton(_loc1_ - 1).isToTheLeftOf(mPagination.getPageButton(_loc1_));
				}
				mPagination.getPageButton(_loc1_).upNavigation = mUIOffers[mUIOffers.length - 1];
				mPagination.getPageButton(_loc1_).downNavigation = mHeroWithEquipPicker.getFirstHeroSlotUIObject();
				_loc1_++;
			}
			mHeroWithEquipPicker.resetHeroWithEquipPickerMenuNavigation();
			mHeroWithEquipPicker.setupHeroWithEquipPickerMenuNavigation(mPagination.getPageButton(0));
		}
	}

	public function resetUIShopCategoriesNavigationLinks() {
		mSpecialCategoryButton.clearDownNavigation();
		mHeroCategoryButton.clearDownNavigation();
		mSkinCategoryButton.clearDownNavigation();
		mWeaponCategoryButton.clearDownNavigation();
		mChestCategoryButton.clearDownNavigation();
		mPetCategoryButton.clearDownNavigation();
		mStuffCategoryButton.clearDownNavigation();
		mKeyCategoryButton.clearDownNavigation();
	}

	function setShopFocusedObjectAfterRefreshing() {
		mDBFacade.menuNavigationController.setFocusedUiObject(getNextTabButton(mCurrentTab));
		if (mPagination.numPages > 1) {
			if (mPagination.currentPage + 1 < mPagination.numPages) {
				mDBFacade.menuNavigationController.setFocusedUiObject(mPagination.getPageButton((mPagination.currentPage + 1:Int)));
			} else {
				mDBFacade.menuNavigationController.setFocusedUiObject(mPagination.getPageButton(0));
			}
		}
	}

	function getNextTabButton(currentTab:String):UIRadioButton {
		if (currentTab == "SPECIAL") {
			return mHeroCategoryButton;
		}
		if (currentTab == "HERO") {
			return mSkinCategoryButton;
		}
		if (currentTab == "SKIN") {
			return mWeaponCategoryButton;
		}
		if (currentTab == "WEAPON") {
			return mChestCategoryButton;
		}
		if (currentTab == "CHEST") {
			return mPetCategoryButton;
		}
		if (currentTab == "PET") {
			return mStuffCategoryButton;
		}
		if (currentTab == "STUFF") {
			return mKeyCategoryButton;
		}
		if (currentTab == "KEY") {
			return mSpecialCategoryButton;
		}
		Logger.warn("currentTab cannot be null");
		return null;
	}
}
