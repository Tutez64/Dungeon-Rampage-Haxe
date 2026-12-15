package uI.inventory;

import account.AvatarInfo;
import account.InventoryBaseInfo;
import account.ItemInfo;
import brain.logger.Logger;
import brain.uI.UIObject;
import brain.utils.TextUtil;
import facade.DBFacade;
import facade.GameMasterLocale;
import facade.Locale;
import gameMasterDictionary.GMWeaponItem;
import gameMasterDictionary.GMWeaponMastertype;
import uI.modifiers.UIModifier;
import flash.display.DisplayObject;
import flash.display.MovieClip;
import flash.geom.Point;
import flash.text.TextField;

/*internal*/
class WeaponInfoCard extends TypedItemInfoCard {
	static inline final ITEM_CARD_LEVEL_REQUIREMENT = "ITEM_CARD_LEVEL_REQUIREMENT";

	static inline final VINTAGE_WEAPON_PREFIX = "HERO_LEGACY_";

	var mHoldIcon:CardFocusIcon;

	var mHoldTooltip:UITapHoldTooltip;

	var mTapIcon:CardFocusIcon;

	var mTapTooltip:UITapHoldTooltip;

	var mPowerIcon:MovieClip;

	var mPowerLabel:TextField;

	var mLevelRequirement:TextField;

	var mLevelRequirementNotMet:TextField;

	var mWeaponTypeLabel:TextField;

	var mWeaponTypeUnequippableLabel:TextField;

	var mModifierTitle:TextField;

	var mModifiersList:Vector<UIModifier>;

	var mModifierSlots:Vector<ModifierSlotFocus>;

	var mGreyNodes:Vector<DisplayObject>;

	var mWeaponDescTooltip:UIWeaponDescTooltip;

	var mShownItem:ItemInfo;

	var mAttackIconLoad:UInt = 0;

	public function new(card:ItemInfoCard, dbFacade:DBFacade, chargeTooltipClass:Dynamic) {
		var root:MovieClip;
		var slot:Int;
		mModifiersList = new Vector<UIModifier>();
		mModifierSlots = new Vector<ModifierSlotFocus>();
		super(card, dbFacade);
		root = card.root;
		Locale.setText(ASCompat.coerce((root : ASAny).ability.label_charge, flash.text.TextField), "HOLD");
		mHoldIcon = new CardFocusIcon(mDBFacade, ASCompat.coerce((root : ASAny).ability.icon, flash.display.MovieClip));
		ASCompat.setProperty((root : ASAny).ability.mana_icon_hold, "visible", false);
		ASCompat.setProperty((root : ASAny).ability.mana_icon_tap, "visible", false);
		mHoldTooltip = new UITapHoldTooltip(mDBFacade, chargeTooltipClass);
		mHoldIcon.tooltip = mHoldTooltip;
		mHoldIcon.tooltipPos = new Point(0, mHoldIcon.root.height * 0.5);
		mHoldTooltip.visible = false;
		Locale.setText(ASCompat.coerce((root : ASAny).ability.label_tap, flash.text.TextField), "TAP");
		mTapIcon = new CardFocusIcon(mDBFacade, ASCompat.coerce((root : ASAny).ability.tap_icon, flash.display.MovieClip));
		mTapTooltip = new UITapHoldTooltip(mDBFacade, chargeTooltipClass);
		mTapIcon.tooltip = mTapTooltip;
		mTapIcon.tooltipPos = new Point(0, mTapIcon.root.height * 0.5);
		mTapTooltip.visible = false;
		mWeaponTypeLabel = ASCompat.coerce((root : ASAny).weapon_type_label, flash.text.TextField);
		mWeaponTypeUnequippableLabel = ASCompat.coerce((root : ASAny).weapon_type_label_unequippable, flash.text.TextField);
		mPowerIcon = ASCompat.coerce((root : ASAny).power, flash.display.MovieClip);
		mPowerLabel = ASCompat.coerce((root : ASAny).power.label, flash.text.TextField);
		Locale.setText(ASCompat.coerce((root : ASAny).power.attack_label, flash.text.TextField), "POWER");
		mLevelRequirement = ASCompat.coerce((root : ASAny).level_requirement, flash.text.TextField);
		mLevelRequirementNotMet = ASCompat.coerce((root : ASAny).level_requirement_not_met, flash.text.TextField);
		mModifierTitle = ASCompat.coerce((root : ASAny).ability.label_modifier, flash.text.TextField);
		mGreyNodes = Vector.ofArray(([
			mHoldIcon.root,
			mTapIcon.root,
			mPowerIcon,
			ASCompat.coerce((root : ASAny).unequippable, flash.display.DisplayObject),
			ASCompat.coerce((root : ASAny).ability.modifier_icon_1, flash.display.DisplayObject),
			ASCompat.coerce((root : ASAny).ability.modifier_icon_2, flash.display.DisplayObject),
			ASCompat.coerce((root : ASAny).ability.modifier_icon_3, flash.display.DisplayObject)
		] : Array<DisplayObject>));
		slot = 1;
		while (slot <= 3) {
			mModifierSlots.push(new ModifierSlotFocus(mDBFacade, ASCompat.coerce((root : ASAny).ability["modifier_icon_" + slot], flash.display.MovieClip)));
			slot = slot + 1;
		}
		card.assetLoader.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/UI/db_UI_town.swf"), function(param1:brain.assetRepository.SwfAsset) {
			if (mCard == null) {
				return;
			}
			mWeaponDescTooltip = new UIWeaponDescTooltip(mDBFacade, param1.getClass("weapon_desc_tooltip"));
			mWeaponDescTooltip.place(0, 70);
			mCard.itemIcon.tooltip = mWeaponDescTooltip;
			updateDescTooltip();
		});
	}

	static function linkRow(row:Array<ASAny>, returnObject:UIObject) {
		var _loc3_ = 0;
		_loc3_ = 1;
		while (_loc3_ < row.length) {
			cast(row[_loc3_ - 1], UIObject).isToTheLeftOf(cast(row[_loc3_], UIObject));
			_loc3_++;
		}
		if (row.length > 0 && returnObject != null) {
			cast(row[row.length - 1], UIObject).rightNavigation = returnObject;
		}
	}

	override public function destroy() {
		mTapTooltip.destroy();
		mTapIcon.destroy();
		mHoldTooltip.destroy();
		mHoldIcon.destroy();
		mTapTooltip = null;
		mTapIcon = null;
		mHoldTooltip = null;
		mHoldIcon = null;
		if (mWeaponDescTooltip != null) {
			mWeaponDescTooltip.destroy();
			mWeaponDescTooltip = null;
		}
		clearModifiers();
		mModifiersList = null;
		var _loc1_:ModifierSlotFocus;
		final __ax4_iter_368 = mModifierSlots;
		if (checkNullIteratee(__ax4_iter_368))
			for (_tmp_ in __ax4_iter_368) {
				_loc1_ = _tmp_;
				_loc1_.destroy();
			}
		mModifierSlots = null;
		mShownItem = null;
		super.destroy();
	}

	override public function show(info:InventoryBaseInfo) {
		var _loc3_ = ASCompat.reinterpretAs(info, ItemInfo);
		var _loc2_ = _loc3_.gmWeaponItem;
		mShownItem = _loc3_;
		mCard.hideEquipButton();
		setupEquipButton(_loc3_);
		if (_loc2_.Constant.indexOf("HERO_LEGACY_") == 0) {
			mCard.hideSellButton();
		} else {
			mCard.showSellPrice((_loc3_.sellCoins : UInt));
		}
		TextUtil.setText(mCard.title, GameMasterLocale.getGameMasterSubString("WEAPON_AESTHETIC_NAME", _loc3_.weaponAestheticConstant).toUpperCase());
		clearModifiers();
		mCard.loadIcon();
		ASCompat.setProperty((mCard.root : ASAny).ability, "visible", true);
		mCard.description.visible = false;
		updateDescTooltip();
		showAttackIcons(_loc2_);
		loadItemType(_loc2_);
		mPowerIcon.visible = true;
		mPowerLabel.visible = true;
		TextUtil.setText(mPowerLabel, Std.string(_loc3_.power));
		TextUtil.setText(mLevelRequirement, Locale.getString("ITEM_CARD_LEVEL_REQUIREMENT") + _loc3_.requiredLevel);
		TextUtil.setText(mLevelRequirementNotMet, Locale.getString("ITEM_CARD_LEVEL_REQUIREMENT") + _loc3_.requiredLevel);
		showEquippability(_loc3_);
		showModifiersAndName(_loc3_);
	}

	override public function hide() {
		mShownItem = null;
		mAttackIconLoad = mAttackIconLoad + 1;
		ASCompat.setProperty((mCard.root : ASAny).ability, "visible", false);
		ASCompat.setProperty((mCard.root : ASAny).unequippable, "visible", false);
		mPowerIcon.visible = false;
		mPowerLabel.visible = false;
		mLevelRequirement.visible = false;
		mLevelRequirementNotMet.visible = false;
		mWeaponTypeLabel.visible = false;
		mWeaponTypeUnequippableLabel.visible = false;
		mModifierTitle.visible = false;
		clearModifiers();
		if (mWeaponDescTooltip != null) {
			mWeaponDescTooltip.visible = false;
		}
		ItemInfoCard.setGreyscale(mGreyNodes, false);
		var _loc3_ = iconFocusables();
		var _loc1_ = mDBFacade.menuNavigationController;
		if (_loc1_ != null && _loc3_.indexOf(_loc1_.focusedUiObject) != -1) {
			mCard.moveFocusOffInfoCardBeforeEquip();
		}
		mTapTooltip.visible = false;
		mHoldTooltip.visible = false;
		var _loc2_:UIObject;
		if (checkNullIteratee(_loc3_))
			for (_tmp_ in _loc3_) {
				_loc2_ = ASCompat.coerce(_tmp_, brain.uI.UIObject);
				_loc2_.clearNavigationAndInteractions();
			}
	}

	override public function get_fallbackFocus():UIObject {
		return mShownItem != null ? mCard.itemIcon : null;
	}

	override public function setupMenuNavigation(returnObject:UIObject) {
		var focusable:UIObject;
		var gmWeaponItem:GMWeaponItem;
		var icons:Array<ASAny>;
		var modifiers:Array<ASAny>;
		var modifierSlot:ModifierSlotFocus;
		var buttons:Array<ASAny>;
		var focusableButtons:Array<ASAny>;
		var aboveButtons:Array<ASAny>;
		final __ax4_iter_369 = iconFocusables();
		if (checkNullIteratee(__ax4_iter_369))
			for (_tmp_ in __ax4_iter_369) {
				focusable = ASCompat.coerce(_tmp_, brain.uI.UIObject);
				focusable.clearNavigationAndInteractions();
			}
		if (mShownItem == null) {
			return;
		}
		gmWeaponItem = mShownItem.gmWeaponItem;
		icons = [mCard.itemIcon];
		if (ASCompat.stringAsBool(gmWeaponItem.TapIcon)) {
			icons.push(mTapIcon);
		}
		if (ASCompat.stringAsBool(gmWeaponItem.HoldIcon)) {
			icons.push(mHoldIcon);
		}
		modifiers = [];
		final __ax4_iter_370 = mModifierSlots;
		if (checkNullIteratee(__ax4_iter_370))
			for (_tmp_ in __ax4_iter_370) {
				modifierSlot = _tmp_;
				if (modifierSlot.canBeFocused()) {
					modifiers.push(modifierSlot);
				}
			}
		buttons = [mCard.mSellButton, mCard.mEquipButton];
		focusableButtons = ASCompat.ASArray.filter(buttons, function(param1:UIObject, param2:Int, param3:Array<ASAny>):Bool {
			return param1.canBeFocused();
		});
		linkRow(icons, returnObject);
		linkRow(modifiers, returnObject);
		aboveButtons = modifiers.length > 0 ? modifiers : icons;
		if (modifiers.length > 0) {
			linkDown(icons, modifiers);
			linkUp(modifiers, icons);
		}
		linkDown(aboveButtons, focusableButtons);
		linkUp(buttons, aboveButtons);
	}

	function iconFocusables():Array<ASAny> {
		var _loc2_:Array<ASAny> = [mCard.itemIcon, mTapIcon, mHoldIcon];
		var _loc1_:ModifierSlotFocus;
		final __ax4_iter_371 = mModifierSlots;
		if (checkNullIteratee(__ax4_iter_371))
			for (_tmp_ in __ax4_iter_371) {
				_loc1_ = _tmp_;
				_loc2_.push(_loc1_);
			}
		return _loc2_;
	}

	function linkDown(upper:Array<ASAny>, lower:Array<ASAny>) {
		var _loc4_:UIObject = null;
		var _loc3_:UIObject;
		if (checkNullIteratee(upper))
			for (_tmp_ in upper) {
				_loc3_ = ASCompat.coerce(_tmp_, brain.uI.UIObject);
				_loc4_ = nearestByX(_loc3_, lower);
				if (_loc4_ != null) {
					_loc3_.downNavigation = _loc4_;
				}
			}
	}

	function linkUp(lower:Array<ASAny>, upper:Array<ASAny>) {
		var _loc4_:UIObject = null;
		var _loc3_:UIObject;
		if (checkNullIteratee(lower))
			for (_tmp_ in lower) {
				_loc3_ = ASCompat.coerce(_tmp_, brain.uI.UIObject);
				_loc4_ = nearestByX(_loc3_, upper);
				if (_loc4_ != null) {
					_loc3_.upNavigation = _loc4_;
				}
			}
	}

	function nearestByX(from:UIObject, candidates:Array<ASAny>):UIObject {
		var _loc7_:UIObject = null;
		var _loc4_ = Math.NaN;
		var _loc6_:Float = 1.7976931348623157e+308;
		var _loc5_ = centerX(from);
		var _loc3_:UIObject;
		if (checkNullIteratee(candidates))
			for (_tmp_ in candidates) {
				_loc3_ = ASCompat.coerce(_tmp_, brain.uI.UIObject);
				_loc4_ = Math.abs(centerX(_loc3_) - _loc5_);
				if (_loc4_ < _loc6_) {
					_loc7_ = _loc3_;
					_loc6_ = _loc4_;
				}
			}
		return _loc7_;
	}

	function centerX(uiObject:UIObject):Float {
		var _loc3_ = ASCompat.coerce(uiObject == mCard.itemIcon ? ASCompat.coerce((mCard.root : ASAny).icon_slot, flash.display.DisplayObject) : uiObject.root,
			flash.display.DisplayObject);
		var _loc2_ = _loc3_.getBounds(mCard.root);
		return _loc2_.x + _loc2_.width * 0.5;
	}

	function setupEquipButton(itemInfo:ItemInfo) {
		if (itemInfo.avatarId == 0) {
			mCard.showEquipButton("ITEM_CARD_EQUIP", function() {
				mCard.loadEquipOnAvatarPopup();
			});
		} else if (mDBFacade.dbAccountInfo.inventoryInfo.isThereEmptySpaceInWeaponStorage()) {
			mCard.mEquipButton.enabled = true;
			mCard.showEquipButton("ITEM_CARD_UNEQUIP", function() {
				mCard.moveFocusOffInfoCardBeforeEquip();
				mDBFacade.dbAccountInfo.inventoryInfo.unequipItemOffAvatar(itemInfo, mCard.refreshInventoryCallback);
			});
		}
	}

	function updateDescTooltip() {
		if (mWeaponDescTooltip == null) {
			return;
		}
		if (mShownItem == null) {
			mWeaponDescTooltip.visible = false;
		} else {
			mWeaponDescTooltip.setWeaponItem(mShownItem.gmWeaponItem, mShownItem.requiredLevel, mShownItem.legendaryModifier > 0);
			mWeaponDescTooltip.visible = true;
		}
		mCard.itemIcon.refreshGlow();
	}

	function showAttackIcons(gmWeaponItem:GMWeaponItem) {
		var _loc2_:String = null;
		mAttackIconLoad = mAttackIconLoad + 1;
		mTapIcon.visible = false;
		mTapTooltip.visible = false;
		while (mTapIcon.root.numChildren > 1) {
			mTapIcon.root.removeChildAt(1);
		}
		if (ASCompat.stringAsBool(gmWeaponItem.TapIcon) && gmWeaponItem.TapIcon != "") {
			loadAttackIcon(mTapIcon, mTapTooltip, gmWeaponItem.TapIcon,
				GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_TAP_TITLE", gmWeaponItem.Constant),
				GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_TAP_DESCRIPTION", gmWeaponItem.Constant));
		}
		while (mHoldIcon.root.numChildren > 1) {
			mHoldIcon.root.removeChildAt(1);
			mHoldTooltip.visible = false;
		}
		if (ASCompat.stringAsBool(gmWeaponItem.HoldIcon) && gmWeaponItem.HoldIcon != "") {
			_loc2_ = gmWeaponItem.WeaponController != null ? GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_CONTROLLER",
				gmWeaponItem.WeaponController) : gmWeaponItem.HoldTitle;
			loadAttackIcon(mHoldIcon, mHoldTooltip, gmWeaponItem.HoldIcon, _loc2_,
				GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_HOLD_DESCRIPTION", gmWeaponItem.Constant));
		}
	}

	function loadAttackIcon(slot:CardFocusIcon, tooltip:UITapHoldTooltip, iconName:String, title:String, description:String) {
		var load:UInt;
		slot.visible = true;
		load = mAttackIconLoad;
		mCard.assetLoader.getSwfAsset(DBFacade.buildFullDownloadPath("Resources/Art2D/Icons/weapon_ability/db_icons_weapon_ability.swf"),
			function(param1:brain.assetRepository.SwfAsset) {
				if (mCard == null || load != mAttackIconLoad) {
					return;
				}
				var _loc3_ = param1.getClass(iconName);
				if (_loc3_ == null) {
					return;
				}
				var _loc2_ = ASCompat.coerce(ASCompat.createInstance(_loc3_, []), flash.display.MovieClip);
				_loc2_.scaleX = _loc2_.scaleY = 0.5;
				slot.root.addChild(_loc2_);
				tooltip.setValues(title, description);
				tooltip.visible = true;
				slot.tooltipPos = new Point(0, slot.root.height * 0.5);
				slot.refreshGlow();
			});
	}

	function loadItemType(gmWeaponItem:GMWeaponItem) {
		var _loc4_:String = null;
		var _loc3_ = gmWeaponItem.MasterType;
		var _loc2_ = ASCompat.coerce(mDBFacade.gameMaster.weaponSubtypeByConstant.itemFor(_loc3_), gameMasterDictionary.GMWeaponMastertype);
		if (_loc2_ != null) {
			mWeaponTypeLabel.visible = true;
			mWeaponTypeUnequippableLabel.visible = true;
			_loc4_ = GameMasterLocale.getGameMasterSubString("WEAPON_ITEM_NAME", gmWeaponItem.Constant).toUpperCase();
			TextUtil.setText(mWeaponTypeLabel, _loc4_);
			TextUtil.setText(mWeaponTypeUnequippableLabel, _loc4_);
		} else {
			mWeaponTypeLabel.visible = false;
			mWeaponTypeUnequippableLabel.visible = false;
			Logger.error("Weapon master type not found: " + _loc3_);
		}
	}

	function showEquippability(itemInfo:ItemInfo) {
		var _loc4_:AvatarInfo = null;
		var _loc3_ = mCard.heroEquipPicker;
		if (_loc3_ == null || _loc3_.currentlySelectedHero == null) {
			_loc4_ = mDBFacade.dbAccountInfo.activeAvatarInfo;
		} else {
			_loc4_ = mDBFacade.dbAccountInfo.inventoryInfo.getAvatarInfoForHeroType(_loc3_.currentlySelectedHero.Id);
		}
		var _loc2_ = (1 : UInt);
		if (_loc4_ != null && _loc4_.levelForWeaponComparison >= itemInfo.requiredLevel) {
			mLevelRequirement.visible = true;
			mLevelRequirementNotMet.visible = false;
		} else {
			mLevelRequirement.visible = false;
			mLevelRequirementNotMet.visible = true;
			_loc2_ = (2 : UInt);
		}
		if (_loc4_ != null
			&& mDBFacade.dbAccountInfo.inventoryInfo.canAvatarEquipThisMasterType(_loc4_, itemInfo.gmWeaponItem.MasterType)) {
			mWeaponTypeUnequippableLabel.visible = false;
			mWeaponTypeLabel.visible = true;
		} else {
			mWeaponTypeUnequippableLabel.visible = true;
			mWeaponTypeLabel.visible = false;
			_loc2_ = (3 : UInt);
		}
		mCard.mEquipButton.enabled = itemInfo.avatarId != 0 || _loc2_ == 1;
		switch (_loc2_ - 1) {
			case 0:
				ASCompat.setProperty((mCard.root : ASAny).unequippable, "visible", false);
				TextUtil.setText(mCard.description, itemInfo.Description);
				mCard.greyOut(false, mGreyNodes);

			case 1:
				ASCompat.setProperty((mCard.root : ASAny).unequippable, "visible", true);
				Locale.setText(mCard.description, "ITEM_CARD_UNUSABLE_LEVEL");
				mCard.greyOut(true, mGreyNodes);

			case 2:
				ASCompat.setProperty((mCard.root : ASAny).unequippable, "visible", true);
				Locale.setText(mCard.description, "ITEM_CARD_UNUSABLE_MASTERCLASS");
				mCard.greyOut(true, mGreyNodes);
		}
		mTapIcon.refreshGlow();
		mHoldIcon.refreshGlow();
	}

	function showModifiersAndName(itemInfo:ItemInfo) {
		var _loc3_:UIModifier = null;
		var _loc4_ = 0;
		var _loc5_ = ASCompat.coerce((mCard.root : ASAny).ability, flash.display.MovieClip);
		mModifierTitle.visible = true;
		Locale.setText(mModifierTitle, "MODIFIERS");
		var _loc2_ = "";
		var _loc8_ = itemInfo.modifiers;
		_loc4_ = 0;
		while (_loc4_ < _loc8_.length) {
			_loc3_ = new UIModifier(mDBFacade, ASCompat.reinterpretAs(_loc5_.getChildByName("modifier_icon_" + Std.string((_loc4_ + 1))), MovieClip),
				_loc8_[_loc4_].Constant);
			mModifiersList.push(_loc3_);
			mModifierSlots[_loc4_].modifier = _loc3_;
			_loc2_ += GameMasterLocale.getGameMasterSubString("MODIFIER_NAME", _loc8_[_loc4_].Constant).toUpperCase() + " ";
			_loc4_++;
		}
		var _loc6_ = _loc2_ + mCard.title.text;
		if (itemInfo.legendaryModifier > 0) {
			_loc3_ = new UIModifier(mDBFacade, ASCompat.reinterpretAs(_loc5_.getChildByName("modifier_icon_3"), MovieClip), "", (0 : UInt), true,
				itemInfo.legendaryModifier);
			mModifiersList.push(_loc3_);
			mModifierSlots[2].modifier = _loc3_;
			_loc6_ = GameMasterLocale.getGameMasterSubString("WEAPON_AESTHETIC_NAME", itemInfo.gmWeaponItem.getWeaponAesthetic((0 : UInt), true).Constant);
		}
		var _loc7_ = mCard.title;
		TextUtil.setText(_loc7_, _loc6_.toUpperCase());
		_loc7_.y = _loc7_.numLines == 1 ? mCard.titleY + _loc7_.height * 0.2 : mCard.titleY;
	}

	function clearModifiers() {
		var _loc2_:ModifierSlotFocus;
		final __ax4_iter_372 = mModifierSlots;
		if (checkNullIteratee(__ax4_iter_372))
			for (_tmp_ in __ax4_iter_372) {
				_loc2_ = _tmp_;
				_loc2_.modifier = null;
			}
		var _loc1_:UIModifier;
		final __ax4_iter_373 = mModifiersList;
		if (checkNullIteratee(__ax4_iter_373))
			for (_tmp_ in __ax4_iter_373) {
				_loc1_ = _tmp_;
				_loc1_.destroy();
			}
		mModifiersList.length = 0;
	}
}
