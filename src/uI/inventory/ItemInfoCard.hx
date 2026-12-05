package uI.inventory;

import account.InventoryBaseInfo;
import account.ItemInfo;
import account.PetInfo;
import account.StackableInfo;
import brain.assetRepository.AssetLoadingComponent;
import brain.logger.Logger;
import brain.sceneGraph.SceneGraphManager;
import brain.uI.UIButton;
import brain.uI.UIObject;
import brain.utils.MemoryTracker;
import brain.utils.TextUtil;
import dBGlobals.DBGlobal;
import facade.DBFacade;
import facade.Locale;
import uI.equipPicker.HeroWithEquipPicker;
import uI.equipPicker.PetsWithEquipPicker;
import flash.display.DisplayObject;
import flash.display.MovieClip;
import flash.filters.GlowFilter;
import flash.geom.Point;
import flash.text.TextField;

class ItemInfoCard extends UIObject {
	static final ITEM_ICON_GLOW:GlowFilter = new GlowFilter((16633879 : UInt), 1, 18, 18, 3);

	var mDBFacade:DBFacade;

	var mInfo:InventoryBaseInfo;

	var mAssetLoadingComponent:AssetLoadingComponent;

	var mDescription:TextField;

	var mItemParent:CardFocusIcon;

	var mIconLoad:UInt = 0;

	var mLabel:TextField;

	var mTitleY:Float = Math.NaN;

	var mOriginalXValueForIcon:Float = Math.NaN;

	var mSellPriceLabel:TextField;

	@:allow(uI.inventory) var mSellButton:UIButton;

	@:allow(uI.inventory) var mEquipButton:UIButton;

	var mOriginalPosForEquipButton:Point;

	var mCloseButton:UIButton;

	var mEquipPopup:EquipItemToSlotPopup;

	var mSellItemCallback:ASFunction;

	var mHeroEquipPicker:HeroWithEquipPicker;

	var mRefreshInventoryCallback:ASFunction;

	var mWeaponCard:WeaponInfoCard;

	var mPetCard:PetInfoCard;

	var mStackableCard:StackableInfoCard;

	var mActiveCard:TypedItemInfoCard;

	public function new(dbFacade:DBFacade, root:MovieClip, chargeTooltipClass:Dynamic, heroEquipPicker:HeroWithEquipPicker,
			petEquipPicker:PetsWithEquipPicker, refreshInventoryCallback:ASFunction, allowCloseButton:Bool = true, sellItemCallback:ASFunction = null,
			closeButtonCallback:ASFunction = null) {
		super(dbFacade, root);
		mDBFacade = dbFacade;
		mHeroEquipPicker = heroEquipPicker;
		mRefreshInventoryCallback = refreshInventoryCallback;
		mAssetLoadingComponent = new AssetLoadingComponent(mDBFacade);
		mDescription = ASCompat.coerce((mRoot : ASAny).description, flash.text.TextField);
		mItemParent = new CardFocusIcon(mDBFacade, ASCompat.coerce((mRoot : ASAny).item_icon, flash.display.MovieClip), false, ITEM_ICON_GLOW);
		mOriginalXValueForIcon = ASCompat.toNumberField((mRoot : ASAny).item_icon, "x");
		mLabel = ASCompat.coerce((mRoot : ASAny).label, flash.text.TextField);
		mTitleY = mLabel.y;
		mSellButton = new UIButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).sell, flash.display.MovieClip));
		mSellButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		Locale.setText(mSellButton.label, "ITEM_CARD_SELL");
		mSellPriceLabel = ASCompat.dynamicAs((mRoot : ASAny).sell.sell_text, TextField);
		mSellPriceLabel.text = "";
		mSellButton.enabled = false;
		mSellItemCallback = sellItemCallback;
		mSellButton.releaseCallback = function() {
			mSellItemCallback(mInfo);
		};
		mEquipButton = new UIButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).equip, flash.display.MovieClip));
		mEquipButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		mOriginalPosForEquipButton = new Point(mEquipButton.root.x, mEquipButton.root.y);
		mCloseButton = new UIButton(mDBFacade, ASCompat.coerce((mRoot : ASAny).close, flash.display.MovieClip));
		mCloseButton.rolloverFilter = DBGlobal.UI_ROLLOVER_FILTER;
		mCloseButton.releaseCallback = closeButtonCallback;
		mCloseButton.visible = allowCloseButton;
		mWeaponCard = new WeaponInfoCard(this, mDBFacade, chargeTooltipClass);
		mPetCard = new PetInfoCard(this, mDBFacade, petEquipPicker);
		mStackableCard = new StackableInfoCard(this, mDBFacade);
		mWeaponCard.hide();
		mPetCard.hide();
		mStackableCard.hide();
		this.visible = false;
	}

	@:allow(uI.inventory) static function setGreyscale(nodes:Vector<DisplayObject>, value:Bool) {
		var _loc3_ = SceneGraphManager.getGrayScaleSaturationFilter(5);
		var _loc4_:DisplayObject;
		if (checkNullIteratee(nodes))
			for (_tmp_ in nodes) {
				_loc4_ = _tmp_;
				if (_loc4_ != null) {
					_loc4_.filters = cast(value ? [_loc3_] : []);
				}
			}
	}

	override public function destroy() {
		mItemParent.destroy();
		mItemParent = null;
		mWeaponCard.destroy();
		mPetCard.destroy();
		mStackableCard.destroy();
		mWeaponCard = null;
		mPetCard = null;
		mStackableCard = null;
		mActiveCard = null;
		mDBFacade = null;
		mAssetLoadingComponent.destroy();
		mSellButton.destroy();
		mEquipButton.destroy();
		mCloseButton.destroy();
		super.destroy();
	}

	@:isVar public var info(never, set):InventoryBaseInfo;

	public function set_info(info:InventoryBaseInfo):InventoryBaseInfo {
		closeEquipCallback();
		mInfo = info;
		var _loc2_ = cardFor(info);
		if (mActiveCard != null && mActiveCard != _loc2_) {
			mActiveCard.hide();
		}
		mActiveCard = _loc2_;
		if (_loc2_ == null) {
			mRoot.visible = false;
			return info;
		}
		resetSharedWidgets();
		_loc2_.show(info);
		mRoot.visible = true;
		return info;
	}

	public function clear() {
		this.info = null;
	}

	function cardFor(info:InventoryBaseInfo):TypedItemInfoCard {
		if (Std.isOfType(info, ItemInfo)) {
			return mWeaponCard;
		}
		if (Std.isOfType(info, StackableInfo)) {
			return mStackableCard;
		}
		if (Std.isOfType(info, PetInfo)) {
			return mPetCard;
		}
		return null;
	}

	function resetSharedWidgets() {
		mEquipButton.root.x = mOriginalPosForEquipButton.x;
		mEquipButton.root.y = mOriginalPosForEquipButton.y;
		mLabel.y = mTitleY;
		mDescription.visible = true;
		setIconOffset(0);
	}

	@:allow(uI.inventory) @:isVar var title(get, never):TextField;

	function get_title():TextField {
		return mLabel;
	}

	@:allow(uI.inventory) @:isVar var titleY(get, never):Float;

	function get_titleY():Float {
		return mTitleY;
	}

	@:allow(uI.inventory) @:isVar var description(get, never):TextField;

	function get_description():TextField {
		return mDescription;
	}

	@:allow(uI.inventory) @:isVar var itemIcon(get, never):CardFocusIcon;

	function get_itemIcon():CardFocusIcon {
		return mItemParent;
	}

	@:allow(uI.inventory) @:isVar var assetLoader(get, never):AssetLoadingComponent;

	function get_assetLoader():AssetLoadingComponent {
		return mAssetLoadingComponent;
	}

	@:allow(uI.inventory) @:isVar var heroEquipPicker(get, never):HeroWithEquipPicker;

	function get_heroEquipPicker():HeroWithEquipPicker {
		return mHeroEquipPicker;
	}

	@:allow(uI.inventory) @:isVar var refreshInventoryCallback(get, never):ASFunction;

	function get_refreshInventoryCallback():ASFunction {
		return mRefreshInventoryCallback;
	}

	@:allow(uI.inventory) function setIconOffset(offsetX:Float) {
		ASCompat.setProperty((mRoot : ASAny).icon_slot, "x", mOriginalXValueForIcon + offsetX);
		mItemParent.root.x = mOriginalXValueForIcon + offsetX;
	}

	@:allow(uI.inventory) function showSellPrice(price:UInt) {
		mSellButton.enabled = true;
		mSellButton.visible = true;
		TextUtil.setText(mSellPriceLabel, Std.string(price));
		mSellPriceLabel.visible = true;
	}

	@:allow(uI.inventory) function hideSellButton() {
		mSellButton.visible = false;
		mSellButton.enabled = false;
		mSellPriceLabel.visible = false;
		mEquipButton.root.x = mOriginalPosForEquipButton.x - 60;
		mEquipButton.root.y = mOriginalPosForEquipButton.y - 10;
	}

	@:allow(uI.inventory) function hideEquipButton() {
		mEquipButton.enabled = false;
		mEquipButton.visible = false;
	}

	@:allow(uI.inventory) function showEquipButton(labelKey:String, releaseCallback:ASFunction) {
		mEquipButton.visible = true;
		mEquipButton.releaseCallback = releaseCallback;
		Locale.setText(mEquipButton.label, labelKey);
	}

	@:allow(uI.inventory) function greyOut(value:Bool, typeNodes:Vector<DisplayObject> = null) {
		setGreyscale(Vector.ofArray(([
			ASCompat.coerce((mRoot : ASAny).bg, flash.display.DisplayObject),
			ASCompat.coerce((mRoot : ASAny).icon_slot, flash.display.DisplayObject),
			ASCompat.coerce((mRoot : ASAny).ribbon, flash.display.DisplayObject),
			mItemParent.root
		] : Array<DisplayObject>)), value);
		if (typeNodes != null) {
			setGreyscale(typeNodes, value);
		}
		mItemParent.refreshGlow();
		mLabel.textColor = value ? (8947848 : UInt) : mInfo.getTextColor();
	}

	@:allow(uI.inventory) function loadIcon() {
		var info = mInfo;
		var load = ++mIconLoad;
		while (mItemParent.root.numChildren > 0) {
			mItemParent.root.removeChildAt(0);
		}
		ItemInfo.loadItemIcon(info.uiSwfFilepath, info.iconName, mItemParent.root, mDBFacade, (70 : UInt), (ASCompat.floatToInt(info.iconScale) : UInt),
			mAssetLoadingComponent, function() {
				var bgColoredExists:Bool;
				var bgSwfPath:String;
				var bgIconName:String;
				var bgIconBorderName:String;
				if (load != mIconLoad) {
					mItemParent.root.removeChildAt(mItemParent.root.numChildren - 1);
					return;
				}
				bgColoredExists = info.hasColoredBackground;
				bgSwfPath = info.backgroundSwfPath;
				bgIconName = info.backgroundIconName;
				bgIconBorderName = info.backgroundIconBorderName;
				if (bgColoredExists) {
					mAssetLoadingComponent.getSwfAsset(DBFacade.buildFullDownloadPath(bgSwfPath), function(param1:brain.assetRepository.SwfAsset) {
						var _loc2_:MovieClip = null;
						var _loc4_:MovieClip = null;
						if (load != mIconLoad) {
							return;
						}
						var _loc5_ = param1.getClass(bgIconBorderName);
						if (_loc5_ != null) {
							_loc2_ = ASCompat.dynamicAs(ASCompat.createInstance(_loc5_, []), MovieClip);
							mItemParent.root.addChildAt(_loc2_, 0);
						}
						var _loc3_ = param1.getClass(bgIconName);
						if (_loc3_ != null) {
							_loc4_ = ASCompat.dynamicAs(ASCompat.createInstance(_loc3_, []), MovieClip);
							mItemParent.root.addChildAt(_loc4_, 1);
						}
					});
				}
		});
	}

	public function loadEquipOnAvatarPopup(isConsumable:Bool = false) {
		closeEquipCallback();
		var _loc4_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(mHeroEquipPicker.currentlySelectedHero.Id);
		if (_loc4_ == null) {
			Logger.error("No avatar info found for currently selected hero type: " + mHeroEquipPicker.currentlySelectedHero.Id);
			return;
		}
		var _loc2_ = ASCompat.reinterpretAs(mInfo, ItemInfo);
		var _loc3_ = ASCompat.reinterpretAs(mInfo, StackableInfo);
		if (_loc2_ == null && _loc3_ == null) {
			Logger.error("Current info on ItemInfoCard is neither an ItemInfo nor a StackableInfo.  info databaseId: "
				+ Std.string((mInfo != null ? (mInfo.databaseId : ASAny) : ("none" : ASAny))));
			return;
		}
		moveFocusOffInfoCardBeforeEquip();
		mEquipPopup = new EquipItemToSlotPopup(mDBFacade, (_loc4_.id : Int), closeEquipCallback,
			ASCompat.coerce(isConsumable ? _loc3_ : _loc2_, account.InventoryBaseInfo), null, isConsumable);
		MemoryTracker.track(mEquipPopup, "EquipItemToSlotPopup - created in ItemInfoCard.loadEquipOnAvatarPopup()");
	}

	@:allow(uI.inventory) function moveFocusOffInfoCardBeforeEquip() {
		var _loc1_ = mEquipButton.rightNavigation;
		if (_loc1_ == null || !_loc1_.canBeFocused()) {
			_loc1_ = mEquipButton.downNavigation;
		}
		if (_loc1_ != null && _loc1_.canBeFocused()) {
			mDBFacade.menuNavigationController.setFocusedUiObject(_loc1_);
		}
	}

	function closeEquipCallback() {
		if (mEquipPopup != null) {
			mEquipPopup.destroy();
			mEquipPopup = null;
		}
	}

	@:allow(uI.inventory) function setupMenuNavigation(returnObject:UIObject = null) {
		mSellButton.clearNavigationAndInteractions();
		mEquipButton.clearNavigationAndInteractions();
		mSellButton.isToTheLeftOf(mEquipButton);
		if (mActiveCard != null) {
			mActiveCard.setupMenuNavigation(returnObject);
		}
	}

	@:allow(uI.inventory) @:isVar var menuEntry(get, never):UIObject;

	function get_menuEntry():UIObject {
		if (mEquipButton.canBeFocused()) {
			return mEquipButton;
		}
		return mActiveCard != null ? mActiveCard.fallbackFocus : null;
	}
}
