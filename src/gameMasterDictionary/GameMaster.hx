package gameMasterDictionary;

import brain.clock.GameClock;
import brain.logger.Logger;
import dBGlobals.As3Compat;
import dBGlobals.DBGlobal;
import haxe.Log;

class GameMaster {
	public var weaponSubtypesSortedByID:Array<ASAny>;

	public var weaponSubtypeById:GMMap;

	public var weaponSubtypeByConstant:GMMap;

	public var weaponItemById:GMMap;

	public var weaponItemByConstant:GMMap;

	public var weaponAestheticByWeaponItemConstant:GMMap;

	public var superStatById:GMMap;

	public var superStatByConstant:GMMap;

	public var stat_bias:StatVector;

	public var stat_MaxCap:StatVector;

	public var stat_BonusMultiplier:StatVector;

	public var statById:GMMap;

	public var statByConstant:GMMap;

	public var stackableById:GMMap;

	public var stackableByConstant:GMMap;

	public var skinsById:GMMap;

	public var rarityById:GMMap;

	public var rarityByConstant:GMMap;

	public var propById:GMMap;

	public var propByConstant:GMMap;

	public var projectileById:GMMap;

	public var projectileByConstant:GMMap;

	public var offerByStackableId:GMMap;

	public var offerById:GMMap;

	public var npcById:GMMap;

	public var npcByConstant:GMMap;

	public var modifiersById:GMMap;

	public var modifiersByConstant:GMMap;

	public var maxAscensionCount:UInt = 0;

	public var mapNodeById:GMMap;

	public var mapNodeByConstant:GMMap;

	public var mapNodeByBitIndex:GMMap;

	public var mSkinsByConstant:GMMap;

	public var mSecurityValue:Int = 0;

	public var mGameMasterJson:ASObject;

	public var mDefaultSkins:GMMap;

	public var legendaryModifiersById:GMMap;

	public var legendaryModifiersByConstant:GMMap;

	public var keysByOfferId:GMMap;

	public var itemDropById:GMMap;

	public var itemDropByConstant:GMMap;

	public var infiniteDungeonsById:GMMap;

	public var infiniteDungeonsByConstant:GMMap;

	public var hintsByConstant:GMMap;

	public var heroWeaponRarityByHeroId:GMMap;

	public var heroById:GMMap;

	public var heroByConstant:GMMap;

	public var dungeonModifierById:GMMap;

	public var dungeonModifierByConstant:GMMap;

	public var dooberDropById:GMMap;

	public var dooberDropByConstant:GMMap;

	public var dooberById:GMMap;

	public var dooberByConstant:GMMap;

	public var dooberByChestId:GMMap;

	public var coliseumTierById:GMMap;

	public var coliseumTierByConstant:GMMap;

	public var chestsById:GMMap;

	public var buffColorTypeById:GMMap;

	public var buffById:GMMap;

	public var buffByConstant:GMMap;

	public var auraById:GMMap;

	public var auraByConstant:GMMap;

	public var attackById:GMMap;

	public var attackByConstant:GMMap;

	public var WeaponMastertypes:Vector<GMWeaponMastertype>;

	public var WeaponItems:Vector<GMWeaponItem>;

	public var WeaponAesthetics:Vector<GMWeaponAesthetic>;

	public var SuperStats:Vector<GMSuperStat>;

	public var Stats:Vector<GMStat>;

	public var Stackables:Vector<GMStackable>;

	public var Skins:Vector<GMSkin>;

	public var Rarity:Vector<GMRarity>;

	public var Props:Vector<GMProp>;

	public var Projectiles:Vector<GMProjectile>;

	public var Offers:Vector<GMOffer>;

	public var Npcs:Vector<GMNpc>;

	public var Modifiers:Vector<GMModifier>;

	public var MapNodes:Vector<GMMapNode>;

	public var LegendaryModifiers:Vector<GMLegendaryModifier>;

	public var Keys:Vector<GMKey>;

	public var ItemDrops:Vector<GMItemDrop>;

	public var Hints:Vector<GMHints>;

	public var Heroes:Vector<GMHero>;

	public var DungeonModifiers:Vector<GMDungeonModifier>;

	public var Doobers:Vector<GMDoober>;

	public var DooberDrops:Vector<GMDooberDrop>;

	public var ColiseumTiers:Vector<GMColiseumTier>;

	public var Chests:Vector<GMChest>;

	public var Buffs:Vector<GMBuff>;

	public var Auras:Vector<GMAura>;

	public var Attacks:Vector<GMAttack>;

	public function new(gameMasterJson:ASObject = /*undefined*/ null, splitTests:ASAny = /*undefined*/ null) {
		var _loc4_ = ASCompat.dynamicAs(null, Error);
		LegendaryModifiers = new Vector<GMLegendaryModifier>();
		Modifiers = new Vector<GMModifier>();
		Rarity = new Vector<GMRarity>();
		Keys = new Vector<GMKey>();
		Chests = new Vector<GMChest>();
		Skins = new Vector<GMSkin>();
		ColiseumTiers = new Vector<GMColiseumTier>();
		Hints = new Vector<GMHints>();
		Stackables = new Vector<GMStackable>();
		Offers = new Vector<GMOffer>();
		Props = new Vector<GMProp>();
		SuperStats = new Vector<GMSuperStat>();
		Stats = new Vector<GMStat>();
		DungeonModifiers = new Vector<GMDungeonModifier>();
		MapNodes = new Vector<GMMapNode>();
		DooberDrops = new Vector<GMDooberDrop>();
		Doobers = new Vector<GMDoober>();
		ItemDrops = new Vector<GMItemDrop>();
		WeaponMastertypes = new Vector<GMWeaponMastertype>();
		WeaponAesthetics = new Vector<GMWeaponAesthetic>();
		WeaponItems = new Vector<GMWeaponItem>();
		Auras = new Vector<GMAura>();
		Buffs = new Vector<GMBuff>();
		Projectiles = new Vector<GMProjectile>();
		Attacks = new Vector<GMAttack>();
		Npcs = new Vector<GMNpc>();
		Heroes = new Vector<GMHero>();
		mGameMasterJson = gameMasterJson;
		try {
			buildDictionary(splitTests);
		} catch (_loc_e_:Dynamic) {
			_loc4_ = ASCompat.asError(_loc_e_);
			Logger.fatal("Failed to process DB_GameMaster_C.json\n" + Std.string(_loc4_.message), _loc4_);
		}
		PostProcess(splitTests);
	}

	public static function getSplitTestString(key:String, defaultValue:String, tests:ASAny):String {
		var _loc6_:ASAny = null;
		var _loc4_ = 0;
		var _loc5_ = As3Compat.values(tests);
		while (_loc4_ < _loc5_.length) {
			_loc6_ = _loc5_[_loc4_];
			_loc4_++;
			if (_loc6_.name == key) {
				return _loc6_.value;
			}
		}
		return defaultValue;
	}

	public function storeHasSaleNow():Bool {
		var _loc3_ = 0;
		var _loc4_ = ASCompat.dynamicAs(null, GMOffer);
		var _loc1_ = 0;
		var _loc2_ = Offers.length;
		while (_loc1_ < _loc2_) {
			_loc3_ = _loc1_++;
			_loc4_ = Offers[_loc3_].get_isOnSaleNow();
			if (_loc4_ != null && ASCompat.toBool(_loc4_.get_isSale())) {
				return true;
			}
		}
		return false;
	}

	public function storeHasNewOffers():Bool {
		var _loc3_ = 0;
		var _loc1_ = 0;
		var _loc2_ = Offers.length;
		while (_loc1_ < _loc2_) {
			_loc3_ = _loc1_++;
			if (Offers[_loc3_].get_isNew()) {
				return true;
			}
		}
		return false;
	}

	public function shouldIncludeOffer(gmOffer:GMOffer, splitTests:ASAny):Bool {
		var _loc3_:Float = 0;
		if (gmOffer.VisibleDate != null) {
			_loc3_ = ASCompat.ASDate.getTime(gmOffer.VisibleDate);
		} else if (gmOffer.StartDate != null) {
			_loc3_ = ASCompat.ASDate.getTime(gmOffer.StartDate);
		}
		var _loc4_:Float = 0;
		if (gmOffer.SoldOutDate != null) {
			_loc4_ = ASCompat.ASDate.getTime(gmOffer.SoldOutDate);
		} else if (gmOffer.EndDate != null) {
			_loc4_ = ASCompat.ASDate.getTime(gmOffer.EndDate);
		}
		var _loc5_ = GameClock.getWebServerTime();
		if (_loc5_ == 0) {
			_loc5_ = ASCompat.ASDate.getTime(GameClock.date);
		}
		if (_loc3_ > 0) {
			if (_loc3_ > _loc5_) {
				return false;
			}
			if (_loc4_ > 0 && _loc4_ < _loc5_) {
				return false;
			}
		} else if (_loc4_ > 0 && _loc4_ < _loc5_) {
			return false;
		}
		return true;
	}

	public function isSkinTypeADefaultSkin(skinType:UInt):Bool {
		return mDefaultSkins.hasKey(skinType);
	}

	public function init() {}

	@:isVar public var securityChecksum(get, never):Int;

	public function get_securityChecksum():Int {
		return mSecurityValue;
	}

	public function getStackableByConstant(skinConstant:String):GMSkin {
		var _loc2_ = ASCompat.coerce(mSkinsByConstant.itemFor(skinConstant), gameMasterDictionary.GMSkin);
		if (_loc2_ == null) {
			Logger.error("Unable to find GMSkin for skinConstant: " + skinConstant);
		}
		return _loc2_;
	}

	public function getSkinByType(skinType:UInt):GMSkin {
		var _loc2_ = ASCompat.coerce(skinsById.itemFor(skinType), gameMasterDictionary.GMSkin);
		if (_loc2_ == null) {
			Logger.error("Unable to find GMSkin for skinType: " + ("" + skinType));
		}
		return _loc2_;
	}

	public function getSkinByConstant(skinConstant:String):GMSkin {
		var _loc2_ = ASCompat.coerce(mSkinsByConstant.itemFor(skinConstant), gameMasterDictionary.GMSkin);
		if (_loc2_ == null) {
			Logger.error("Unable to find GMSkin for skinConstant: " + skinConstant);
		}
		return _loc2_;
	}

	public function getMapNode(idx:UInt):GMMapNode {
		return ASCompat.coerce(mapNodeById.itemFor(idx), gameMasterDictionary.GMMapNode);
	}

	public function getHeroWeaponDropChance(heroId:UInt, mastertype:String):Float {
		var _loc8_ = 0;
		var _loc9_ = ASCompat.dynamicAs(null, GMWeaponItem);
		var _loc10_ = 0;
		var _loc17_ = ASCompat.dynamicAs(null, GMWeaponMastertype);
		var _loc18_ = Math.NaN;
		var _loc3_ = ASCompat.coerce(heroById.itemFor(heroId), gameMasterDictionary.GMHero);
		if (_loc3_ == null) {
			return 0;
		}
		var _loc4_:ASObject = {};
		var _loc5_ = 0;
		var _loc6_ = 0;
		var _loc7_ = WeaponItems.length;
		while (_loc6_ < _loc7_) {
			_loc8_ = _loc6_++;
			_loc9_ = WeaponItems[_loc8_];
			if (!(ASCompat.toBool(_loc9_.DoNotDrop) || ASCompat.toBool(_loc9_.Hidden))) {
				if (As3Compat.truthy(_loc3_.AllowedWeapons.itemFor(_loc9_.MasterType))) {
					_loc10_ = Reflect.hasField(_loc4_, _loc9_.MasterType) ? ASCompat.toInt(Reflect.field(_loc4_, _loc9_.MasterType)) : 0;
					_loc4_[_loc9_.MasterType] = _loc10_ + 1;
					_loc5_++;
				}
			}
		}
		if (_loc5_ == 0) {
			return 0;
		}
		var _loc11_ = Reflect.hasField(_loc4_, mastertype);
		var _loc12_ = _loc11_ ? ASCompat.toNumber(Reflect.field(_loc4_, mastertype)) / _loc5_ : 0;
		var _loc13_:ASAny = heroWeaponRarityByHeroId.itemFor(heroId);
		if (_loc13_ == null) {
			return _loc12_;
		}
		var _loc14_:Float = 0;
		var _loc15_:Float = 0;
		var _loc16_:Float = 0;
		_loc6_ = 0;
		_loc7_ = WeaponMastertypes.length;
		while (_loc6_ < _loc7_) {
			_loc8_ = _loc6_++;
			_loc17_ = WeaponMastertypes[_loc8_];
			_loc18_ = ASCompat.toNumber(Reflect.field(_loc13_, "" + Std.string(_loc17_.Id)));
			if (_loc18_ > 0) {
				if (As3Compat.truthy(_loc3_.AllowedWeapons.itemFor(_loc17_.Constant))) {
					_loc14_ += _loc18_;
					if (_loc17_.Constant == mastertype) {
						_loc15_ = _loc18_;
					}
					if (!Reflect.hasField(_loc4_, _loc17_.Constant)) {
						_loc16_ += _loc18_;
					}
				}
			}
		}
		if (_loc14_ <= 0) {
			return _loc12_;
		}
		_loc18_ = _loc11_ ? _loc15_ / _loc14_ : 0;
		return _loc18_ + _loc12_ * _loc16_ / _loc14_;
	}

	public function getHeroByConstant(heroConstant:String):GMHero {
		var _loc2_ = ASCompat.coerce(heroByConstant.itemFor(heroConstant), gameMasterDictionary.GMHero);
		if (_loc2_ == null) {
			Logger.error("Unable to find GMHero for constant: " + heroConstant);
		}
		return _loc2_;
	}

	public function getActorMap(type:UInt):GMMap {
		if (heroById.hasKey(type)) {
			return heroById;
		}
		if (npcById.hasKey(type)) {
			return npcById;
		}
		Logger.warn("ID: " + ("" + type) + " not found in hero or npc GMMap. Returning null");
		return null;
	}

	public function fixupMapNodeParents() {
		var _loc3_ = 0;
		var _loc4_ = 0;
		var _loc5_ = 0;
		var _loc6_ = 0;
		var _loc7_:ASAny = ASCompat.dynamicAs(null, GMMapNode);
		var _loc1_ = 0;
		var _loc2_ = MapNodes.length;
		while (_loc1_ < _loc2_) {
			_loc3_ = _loc1_++;
			_loc4_ = 0;
			_loc5_ = MapNodes[_loc3_].ChildNodes.length;
			while (_loc4_ < _loc5_) {
				_loc6_ = _loc4_++;
				_loc7_ = mapNodeByConstant.itemFor(MapNodes[_loc3_].ChildNodes[_loc6_]);
				if (_loc7_ != null) {
					ASCompat.dynPush(_loc7_.ParentNodes, MapNodes[_loc3_]);
					MapNodes[_loc3_].ChildNodes[_loc6_] = _loc7_;
				}
			}
		}
	}

	public function destroy() {}

	public function buildDictionary(splitTests:ASAny) {
		var _gthis:GameMaster;
		var _loc6_ = 0;
		var _loc11_ = Math.NaN;
		var _loc12_ = Math.NaN;
		var _loc13_ = 0;
		var _loc14_ = 0;
		var _loc15_ = 0;
		var _loc16_ = Math.NaN;
		var _loc17_ = Math.NaN;
		var _loc18_ = Math.NaN;
		var _loc19_ = (0 : UInt);
		var _loc20_ = (0 : UInt);
		var _loc21_ = (0 : UInt);
		var _loc27_ = ASCompat.dynamicAs(null, GMBuffColorType);
		var _loc30_ = ASCompat.dynamicAs(null, GMModifier);
		var _loc32_ = ASCompat.dynamicAs(null, GMLegendaryModifier);
		var _loc34_ = ASCompat.dynamicAs(null, GMWeaponItem);
		var _loc35_ = ASCompat.dynamicAs(null, GMModifier);
		var _loc42_ = ASCompat.dynamicAs(null, GMInfiniteDungeon);
		var _loc46_:ASAny = ASCompat.dynamicAs(null, GMOffer);
		var _loc48_ = ASCompat.dynamicAs(null, GMOfferDetail);
		var _loc50_ = ASCompat.dynamicAs(null, GMChest);
		var _loc52_ = ASCompat.dynamicAs(null, GMKey);
		var _loc54_ = ASCompat.dynamicAs(null, GMRarity);
		var _loc56_ = ASCompat.dynamicAs(null, GMWeaponAesthetic);
		var _loc57_:ASAny = ASCompat.asVector(null, (_ : GMWeaponAesthetic));
		var _loc58_ = ASCompat.asVector(null, (_ : GMWeaponAesthetic));
		var _loc61_ = ASCompat.dynamicAs(null, GMOffer);
		var _loc62_:ASAny = ASCompat.dynamicAs(null, GMOffer);
		var _loc64_ = ASCompat.dynamicAs(null, GMStackable);
		var _loc66_ = ASCompat.dynamicAs(null, GMHints);
		var _loc68_ = ASCompat.dynamicAs(null, GMColiseumTier);
		var _loc70_ = ASCompat.dynamicAs(null, GMSkin);
		var _loc72_ = ASCompat.dynamicAs(null, GMSkinVisualOverride);
		var _loc73_:ASAny = ASCompat.dynamicAs(null, GMSkin);
		var _loc74_ = false;
		var _loc75_:ASAny = ASCompat.asString(null);
		var _loc76_:ASAny = ASCompat.asString(null);
		_gthis = this;
		mSecurityValue = 0;
		var _loc2_ = 0;
		statById = new GMMap();
		statByConstant = new GMMap();
		var _loc3_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Stats, Array);
		var _loc4_ = 0;
		var _loc5_ = _loc3_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Stats[_loc6_] = new GMStat(_loc3_[_loc6_]);
			statById.add(Stats[_loc6_].Id, Stats[_loc6_]);
			statByConstant.add(Stats[_loc6_].Constant, Stats[_loc6_]);
		}
		superStatById = new GMMap();
		superStatByConstant = new GMMap();
		var _loc7_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.SuperStats, Array);
		_loc4_ = 0;
		_loc5_ = _loc7_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			SuperStats[_loc6_] = new GMSuperStat(_loc7_[_loc6_]);
			superStatById.add(SuperStats[_loc6_].Id, SuperStats[_loc6_]);
			superStatByConstant.add(SuperStats[_loc6_].Constant, SuperStats[_loc6_]);
		}
		heroById = new GMMap();
		heroByConstant = new GMMap();
		var _loc8_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Hero, Array);
		var _loc9_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Leveling, Array);
		var _loc10_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.AscensionLeveling, Array);
		maxAscensionCount = _loc10_.length > 0 ? GMHero.MAX_EFFECTIVE_ASCENSIONS : (0 : UInt);
		_loc4_ = 0;
		_loc5_ = _loc8_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Heroes[_loc6_] = new GMHero(_loc8_[_loc6_], splitTests);
			_loc11_ = 0;
			_loc12_ = 0;
			_loc13_ = 0;
			_loc14_ = _loc9_.length;
			while (_loc13_ < _loc14_) {
				_loc15_ = _loc13_++;
				_loc16_ = ASCompat.toNumberField(_loc9_[_loc15_], "Level");
				_loc17_ = ASCompat.toNumberField(_loc9_[_loc15_], "XpForLevel");
				_loc18_ = ASCompat.toNumberField(_loc9_[_loc15_], "StatPoints");
				if (_loc17_ != 0) {
					_loc11_ += _loc17_;
					_loc12_ += _loc18_;
					Heroes[_loc6_].LoadingOnly_addExpRecord((ASCompat.floatToInt(_loc16_) : UInt), (ASCompat.floatToInt(_loc11_ - 1) : UInt),
						(ASCompat.floatToInt(_loc12_) : UInt));
				}
			}
			_loc13_ = 0;
			_loc14_ = _loc10_.length;
			while (_loc13_ < _loc14_) {
				_loc15_ = _loc13_++;
				_loc19_ = (ASCompat.toInt(_loc10_[_loc15_].Level) : UInt);
				_loc20_ = (ASCompat.toInt(_loc10_[_loc15_].XpForLevel) : UInt);
				_loc21_ = (2 : UInt);
				if (_loc20_ != 0) {
					_loc11_ = _loc20_ + _loc11_;
					_loc12_ = _loc21_ + _loc12_;
					Heroes[_loc6_].LoadingOnly_addAscensionExpRecord(_loc19_, (ASCompat.floatToInt(_loc11_ - 1) : UInt), (ASCompat.floatToInt(_loc12_) : UInt));
				}
			}
			heroById.add(Heroes[_loc6_].Id, Heroes[_loc6_]);
			heroByConstant.add(Heroes[_loc6_].Constant, Heroes[_loc6_]);
			Heroes[_loc6_].HeroSlotHelper(Heroes[_loc6_].StatUpgrade1, 0, Heroes[_loc6_].AmtStat1, this);
			Heroes[_loc6_].HeroSlotHelper(Heroes[_loc6_].StatUpgrade2, 1, Heroes[_loc6_].AmtStat2, this);
			Heroes[_loc6_].HeroSlotHelper(Heroes[_loc6_].StatUpgrade3, 2, Heroes[_loc6_].AmtStat3, this);
			Heroes[_loc6_].HeroSlotHelper(Heroes[_loc6_].StatUpgrade4, 3, Heroes[_loc6_].AmtStat4, this);
			_loc2_ += Heroes[_loc6_].get_SecurityValue();
		}
		_loc2_ %= 1097;
		mSecurityValue += _loc2_;
		_loc2_ = 0;
		npcById = new GMMap();
		npcByConstant = new GMMap();
		var _loc22_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Npc, Array);
		_loc4_ = 0;
		_loc5_ = _loc22_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Npcs[_loc6_] = new GMNpc(_loc22_[_loc6_]);
			npcById.add(Npcs[_loc6_].Id, Npcs[_loc6_]);
			npcByConstant.add(Npcs[_loc6_].Constant, Npcs[_loc6_]);
			_loc2_ += Npcs[_loc6_].get_SecurityValue();
		}
		_loc2_ %= 1097;
		mSecurityValue += _loc2_;
		_loc2_ = 0;
		attackById = new GMMap();
		attackByConstant = new GMMap();
		var _loc23_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Attack, Array);
		_loc4_ = 0;
		_loc5_ = _loc23_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Attacks[_loc6_] = new GMAttack(_loc23_[_loc6_]);
			attackById.add(Attacks[_loc6_].Id, Attacks[_loc6_]);
			attackByConstant.add(Attacks[_loc6_].Constant, Attacks[_loc6_]);
			_loc2_ += Attacks[_loc6_].get_SecurityValue();
		}
		_loc2_ %= 1097;
		mSecurityValue += _loc2_;
		_loc2_ = 0;
		projectileById = new GMMap();
		projectileByConstant = new GMMap();
		var _loc24_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Projectile, Array);
		_loc4_ = 0;
		_loc5_ = _loc24_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Projectiles[_loc6_] = new GMProjectile(_loc24_[_loc6_]);
			projectileById.add(Projectiles[_loc6_].Id, Projectiles[_loc6_]);
			projectileByConstant.add(Projectiles[_loc6_].Constant, Projectiles[_loc6_]);
			_loc2_ += Projectiles[_loc6_].get_SecurityValue();
		}
		_loc2_ %= 1097;
		mSecurityValue += _loc2_;
		_loc2_ = 0;
		buffById = new GMMap();
		buffByConstant = new GMMap();
		var _loc25_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Buff, Array);
		_loc4_ = 0;
		_loc5_ = _loc25_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Buffs[_loc6_] = new GMBuff(_loc25_[_loc6_]);
			buffById.add(Buffs[_loc6_].Id, Buffs[_loc6_]);
			buffByConstant.add(Buffs[_loc6_].Constant, Buffs[_loc6_]);
			_loc2_ += Buffs[_loc6_].get_SecurityValue();
		}
		_loc2_ %= 1097;
		mSecurityValue += _loc2_;
		_loc2_ = 0;
		buffColorTypeById = new GMMap();
		var _loc26_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.BuffColorType, Array);
		_loc4_ = 0;
		_loc5_ = _loc26_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc27_ = new GMBuffColorType(_loc26_[_loc6_]);
			buffColorTypeById.add(_loc27_.Id, _loc27_);
		}
		auraById = new GMMap();
		auraByConstant = new GMMap();
		var _loc28_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Auras, Array);
		_loc4_ = 0;
		_loc5_ = _loc28_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Auras[_loc6_] = new GMAura(_loc28_[_loc6_]);
			auraById.add(Auras[_loc6_].Id, Auras[_loc6_]);
			auraByConstant.add(Auras[_loc6_].Constant, Auras[_loc6_]);
		}
		modifiersById = new GMMap();
		modifiersByConstant = new GMMap();
		var _loc29_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Modifiers, Array);
		_loc4_ = 0;
		_loc5_ = _loc29_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc30_ = new GMModifier(_loc29_[_loc6_]);
			Modifiers[_loc6_] = _loc30_;
			modifiersById.add(_loc30_.Id, _loc30_);
			modifiersByConstant.add(_loc30_.Constant, _loc30_);
		}
		legendaryModifiersById = new GMMap();
		legendaryModifiersByConstant = new GMMap();
		var _loc31_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.LegendaryModifiers, Array);
		_loc4_ = 0;
		_loc5_ = _loc31_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc32_ = new GMLegendaryModifier(_loc31_[_loc6_]);
			LegendaryModifiers[_loc6_] = _loc32_;
			legendaryModifiersById.add(_loc32_.Id, _loc32_);
			legendaryModifiersByConstant.add(_loc32_.Constant, _loc32_);
		}
		weaponItemById = new GMMap();
		weaponItemByConstant = new GMMap();
		var _loc33_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.WeaponItem, Array);
		_loc4_ = 0;
		_loc5_ = _loc33_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc34_ = new GMWeaponItem(_loc33_[_loc6_]);
			WeaponItems[_loc6_] = _loc34_;
			weaponItemById.add(_loc34_.Id, _loc34_);
			weaponItemByConstant.add(_loc34_.Constant, _loc34_);
			_loc13_ = 0;
			_loc14_ = Modifiers.length;
			while (_loc13_ < _loc14_) {
				_loc15_ = _loc13_++;
				_loc35_ = Modifiers[_loc15_];
				if (As3Compat.truthy(Reflect.field(_loc33_[_loc6_], _loc35_.MODIFIER_TYPE))) {
					ASCompat.dynPush(_loc34_.PotentialModifiers, _loc35_);
				}
			}
			_loc13_ = 0;
			_loc14_ = LegendaryModifiers.length;
			while (_loc13_ < _loc14_) {
				_loc15_ = _loc13_++;
				ASCompat.dynPush(_loc34_.PotentialLegendaryModifiers, LegendaryModifiers[_loc15_]);
			}
		}
		weaponSubtypeById = new GMMap();
		weaponSubtypeByConstant = new GMMap();
		weaponSubtypesSortedByID = [];
		var _loc36_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.WeaponMastertype, Array);
		_loc4_ = 0;
		_loc5_ = _loc36_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			WeaponMastertypes[_loc6_] = new GMWeaponMastertype(_loc36_[_loc6_]);
			weaponSubtypeById.add(WeaponMastertypes[_loc6_].Id, WeaponMastertypes[_loc6_]);
			weaponSubtypeByConstant.add(WeaponMastertypes[_loc6_].Constant, WeaponMastertypes[_loc6_]);
			weaponSubtypesSortedByID.push(WeaponMastertypes[_loc6_].Id);
		}
		ASCompat.ASArray.sort(weaponSubtypesSortedByID, function(a:ASAny, b:ASAny):Int {
			var _loc3_ = Std.string(a);
			var _loc4_ = Std.string(b);
			if (_loc3_ < _loc4_) {
				return -1;
			}
			if (_loc3_ > _loc4_) {
				return 1;
			}
			return 0;
		});
		heroWeaponRarityByHeroId = new GMMap();
		var _loc37_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.HeroWeaponRarity, Array);
		_loc4_ = 0;
		_loc5_ = _loc37_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			heroWeaponRarityByHeroId.add(_loc37_[_loc6_].Id, _loc37_[_loc6_]);
		}
		dooberById = new GMMap();
		dooberByConstant = new GMMap();
		dooberByChestId = new GMMap();
		var _loc38_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Doobers, Array);
		_loc4_ = 0;
		_loc5_ = _loc38_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Doobers[_loc6_] = new GMDoober(_loc38_[_loc6_]);
			dooberById.add(Doobers[_loc6_].Id, Doobers[_loc6_]);
			dooberByConstant.add(Doobers[_loc6_].Constant, Doobers[_loc6_]);
			if (Doobers[_loc6_].ChestId > 0) {
				dooberByChestId.add(Doobers[_loc6_].ChestId, Doobers[_loc6_]);
			}
		}
		dooberDropById = new GMMap();
		dooberDropByConstant = new GMMap();
		var _loc39_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.DooberDrop, Array);
		_loc4_ = 0;
		_loc5_ = _loc39_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			DooberDrops[_loc6_] = new GMDooberDrop(_loc39_[_loc6_]);
			dooberDropById.add(DooberDrops[_loc6_].Id, DooberDrops[_loc6_]);
			dooberDropByConstant.add(DooberDrops[_loc6_].Constant, DooberDrops[_loc6_]);
		}
		mapNodeById = new GMMap();
		mapNodeByConstant = new GMMap();
		mapNodeByBitIndex = new GMMap();
		var _loc40_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.MapPage, Array);
		_loc4_ = 0;
		_loc5_ = _loc40_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			MapNodes[_loc6_] = new GMMapNode(_loc40_[_loc6_]);
			mapNodeById.add(MapNodes[_loc6_].Id, MapNodes[_loc6_]);
			mapNodeByConstant.add(MapNodes[_loc6_].Constant, MapNodes[_loc6_]);
			mapNodeByBitIndex.add(MapNodes[_loc6_].BitIndex, MapNodes[_loc6_]);
		}
		addChildrenToParentNodes();
		fixupMapNodeParents();
		infiniteDungeonsById = new GMMap();
		infiniteDungeonsByConstant = new GMMap();
		var _loc41_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.InfiniteDungeons, Array);
		_loc4_ = 0;
		_loc5_ = _loc41_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc42_ = new GMInfiniteDungeon(_loc41_[_loc6_]);
			infiniteDungeonsById.add(_loc42_.Id, _loc42_);
			infiniteDungeonsByConstant.add(_loc42_.Constant, _loc42_);
		}
		dungeonModifierById = new GMMap();
		dungeonModifierByConstant = new GMMap();
		var _loc43_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.DungeonModifier, Array);
		_loc4_ = 0;
		_loc5_ = _loc43_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			DungeonModifiers[_loc6_] = new GMDungeonModifier(_loc43_[_loc6_]);
			dungeonModifierById.add(DungeonModifiers[_loc6_].Id, DungeonModifiers[_loc6_]);
			dungeonModifierByConstant.add(DungeonModifiers[_loc6_].Constant, DungeonModifiers[_loc6_]);
		}
		propById = new GMMap();
		propByConstant = new GMMap();
		var _loc44_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Prop, Array);
		_loc4_ = 0;
		_loc5_ = _loc44_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			Props[_loc6_] = new GMProp(_loc44_[_loc6_]);
			propById.add(Props[_loc6_].Id, Props[_loc6_]);
			propByConstant.add(Props[_loc6_].Constant, Props[_loc6_]);
		}
		offerById = new GMMap();
		var _loc45_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Offers, Array);
		_loc4_ = 0;
		_loc5_ = _loc45_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc46_ = new GMOffer(_loc45_[_loc6_], splitTests);
			if (shouldIncludeOffer(ASCompat.coerce(_loc46_, gameMasterDictionary.GMOffer), splitTests)) {
				Offers.push(ASCompat.coerce(_loc46_, gameMasterDictionary.GMOffer));
				offerById.add(_loc46_.Id, _loc46_);
			}
		}
		offerByStackableId = new GMMap();
		var _loc47_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.OfferDetails, Array);
		_loc4_ = 0;
		_loc5_ = _loc47_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc48_ = new GMOfferDetail(_loc47_[_loc6_]);
			_loc46_ = offerById.itemFor(_loc48_.OfferId);
			if (_loc46_ != null) {
				ASCompat.dynPush(_loc46_.Details, _loc48_);
			}
			if (ASCompat.toNumberField(_loc48_, "StackableId") > 0) {
				offerByStackableId.add(_loc48_.StackableId, _loc46_);
			}
		}
		chestsById = new GMMap();
		var _loc49_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Chests, Array);
		_loc4_ = 0;
		_loc5_ = _loc49_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc50_ = new GMChest(_loc49_[_loc6_]);
			Chests[_loc6_] = _loc50_;
			chestsById.add(_loc50_.Id, _loc50_);
		}
		keysByOfferId = new GMMap();
		var _loc51_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Keys, Array);
		_loc4_ = 0;
		_loc5_ = _loc51_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc52_ = new GMKey(_loc51_[_loc6_]);
			Keys[_loc6_] = _loc52_;
			keysByOfferId.add(_loc52_.OfferId, _loc52_);
		}
		rarityById = new GMMap();
		rarityByConstant = new GMMap();
		var _loc53_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Rarity, Array);
		_loc4_ = 0;
		_loc5_ = _loc53_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc54_ = new GMRarity(_loc53_[_loc6_]);
			Rarity[_loc6_] = _loc54_;
			rarityById.add(_loc54_.Id, _loc54_);
			rarityByConstant.add(_loc54_.Type, _loc54_);
		}
		weaponAestheticByWeaponItemConstant = new GMMap();
		var _loc55_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.WeaponAesthetics, Array);
		_loc4_ = 0;
		_loc5_ = _loc55_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc56_ = new GMWeaponAesthetic(_loc55_[_loc6_]);
			_loc57_ = weaponAestheticByWeaponItemConstant.itemFor(_loc56_.WeaponItemConstant);
			if (_loc57_ == null) {
				_loc58_ = new Vector<GMWeaponAesthetic>();
				_loc58_.push(_loc56_);
				weaponAestheticByWeaponItemConstant.add(_loc56_.WeaponItemConstant, _loc58_);
			} else {
				ASCompat.dynPush(_loc57_, _loc56_);
			}
		}
		var _loc59_ = true;
		var _loc60_ = true;
		_loc4_ = 0;
		_loc5_ = Offers.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc61_ = Offers[_loc6_];
			if (ASCompat.toNumberField(_loc61_, "SaleTargetOfferId") != 0) {
				_loc62_ = offerById.itemFor(_loc61_.SaleTargetOfferId);
				if (_loc62_ == null) {
					Logger.error("Invalid sale from offer: "
						+ ("" + Std.string(_loc61_.Id))
						+ " sale offer: "
						+ ("" + Std.string(_loc61_.SaleTargetOfferId)));
					continue;
				}
				ASCompat.setProperty(_loc61_, "SaleTargetOffer", _loc62_);
				if (_loc62_.SaleOffers == null) {
					ASCompat.setProperty(_loc62_, "SaleOffers", new Vector<GMOffer>());
				}
				ASCompat.dynPush(_loc62_.SaleOffers, _loc61_);
			}
			if (_loc61_.CurrencyType == GMOffer.PREMIUM_CURRENCY && ASCompat.toNumberField(_loc61_, "CoinOfferId") != 0) {
				_loc62_ = offerById.itemFor(_loc61_.CoinOfferId);
				if (_loc62_ == null) {
					Logger.error("Invalid coin offer: " + ("" + Std.string(_loc61_.Id)) + " CoinOfferId: " + ("" + Std.string(_loc61_.CoinOfferId)));
				}
				if (_loc62_.CurrencyType != GMOffer.BASIC_CURRENCY) {
					Logger.error("CoinOfferId must be BASIC_CURRENCY: " + ("" + Std.string(_loc61_.CoinOfferId)));
				}
				ASCompat.setProperty(_loc62_, "IsCoinAltOffer", true);
				if (_loc59_ || _loc61_.Tab == "KEY") {
					ASCompat.setProperty(_loc61_, "CoinOffer", _loc62_);
				}
			}
		}
		stackableById = new GMMap();
		stackableByConstant = new GMMap();
		var _loc63_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Stackables, Array);
		_loc4_ = 0;
		_loc5_ = _loc63_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc64_ = new GMStackable(_loc63_[_loc6_]);
			Stackables[_loc6_] = _loc64_;
			stackableById.add(_loc64_.Id, _loc64_);
			stackableByConstant.add(_loc64_.Constant, _loc64_);
			_loc2_ += Stackables[_loc6_].get_SecurityValue();
		}
		_loc2_ %= 1097;
		mSecurityValue += _loc2_;
		_loc2_ = 0;
		_loc4_ = 0;
		_loc5_ = Offers.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc46_ = Offers[_loc6_];
			if (_loc46_.Details == null) {
				Logger.error("Offer: " + ("" + Std.string(_loc46_.Id)) + " has no offer item details.");
			}
			if (!ASCompat.toBool(_loc46_.IsBundle) && ASCompat.toInt(_loc46_.Details.length) > 1) {
				Logger.error("Offer: " + ("" + Std.string(_loc46_.Id)) + " is not a bundle but has multiple item details.");
			}
		}
		hintsByConstant = new GMMap();
		var _loc65_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Hints, Array);
		_loc4_ = 0;
		_loc5_ = _loc65_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc66_ = new GMHints(_loc65_[_loc6_]);
			Hints[_loc6_] = _loc66_;
			hintsByConstant.add(_loc66_.Constant, _loc66_);
		}
		coliseumTierById = new GMMap();
		coliseumTierByConstant = new GMMap();
		var _loc67_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.ColiseumTiers, Array);
		_loc4_ = 0;
		_loc5_ = _loc67_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc68_ = new GMColiseumTier(_loc67_[_loc6_]);
			ColiseumTiers[_loc6_] = _loc68_;
			coliseumTierById.add(_loc68_.Id, _loc68_);
			coliseumTierByConstant.add(_loc68_.Constant, _loc68_);
		}
		skinsById = new GMMap();
		mSkinsByConstant = new GMMap();
		var _loc69_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.Skins, Array);
		_loc4_ = 0;
		_loc5_ = _loc69_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc70_ = new GMSkin(_loc69_[_loc6_]);
			Skins[_loc6_] = _loc70_;
			skinsById.add(_loc70_.Id, _loc70_);
			mSkinsByConstant.add(_loc70_.Constant, _loc70_);
		}
		var _loc71_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.SkinVisualOverrides, Array);
		if (_loc71_ == null) {
			throw new Error("The SkinVisualOverrides table is missing");
		}
		_loc4_ = 0;
		_loc5_ = _loc71_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc72_ = new GMSkinVisualOverride(_loc71_[_loc6_]);
			_loc73_ = mSkinsByConstant.itemFor(_loc72_.Skin);
			if (_loc73_ == null) {
				throw new Error("SkinVisualOverrides " + ("" + Std.string(_loc72_.Id)) + ": no skin " + Std.string(_loc72_.Skin));
			}
			if (!GMSkinVisualOverride.isChannel(_loc72_.Channel)) {
				throw new Error("SkinVisualOverrides " + ("" + Std.string(_loc72_.Id)) + ": unknown channel " + Std.string(_loc72_.Channel));
			}
			_loc75_ = _loc72_.From;
			if (_loc75_ != null && ASCompat.toNumberField(_loc75_, "length") > 0) {
				_loc76_ = _loc72_.To;
				_loc74_ = !(_loc76_ != null && ASCompat.toNumberField(_loc76_, "length") > 0);
			} else {
				_loc74_ = true;
			}
			if (_loc74_) {
				throw new Error("SkinVisualOverrides " + ("" + Std.string(_loc72_.Id)) + ": From and To are both required");
			}
			if (StringTools.trim(_loc72_.From) != _loc72_.From
				|| StringTools.trim(_loc72_.To) != _loc72_.To
				|| ASCompat.toBool(_loc72_.hasAtlasPath())
				&& StringTools.trim(_loc72_.ToAtlasPath) != _loc72_.ToAtlasPath) {
				throw new Error("SkinVisualOverrides " + ("" + Std.string(_loc72_.Id)) + ": From, To and ToAtlasPath must not start or end with spaces");
			}
			if (!ASCompat.toBool(_loc73_.addVisualOverride(_loc72_))) {
				throw new Error("SkinVisualOverrides " + ("" + Std.string(_loc72_.Id)) + ": " + Std.string(_loc72_.Skin) + " already overrides "
					+ Std.string(_loc72_.Channel) + " " + Std.string(_loc72_.From));
			}
		}
		ASCompat.ASVector.sort(Skins, function(skinA:GMSkin, skinB:GMSkin):Int {
			var _loc7_ = 0;
			var _loc8_ = ASCompat.dynamicAs(null, GMOffer);
			var _loc3_:GMOffer = null;
			var _loc4_:GMOffer = null;
			var _loc5_ = 0;
			var _loc6_ = _gthis.Offers.length;
			while (_loc5_ < _loc6_) {
				_loc7_ = _loc5_++;
				_loc8_ = _gthis.Offers[_loc7_];
				if (_loc8_.Tab == "SKIN" && _loc8_.Location == "STORE" && !ASCompat.toBool(_loc8_.IsBundle) && _loc8_.SaleTargetOffer == null
					&& !ASCompat.toBool(_loc8_.IsCoinAltOffer)) {
					if (ASCompat.toNumberField(_loc8_.Details[0], "SkinId") == skinA.Id) {
						_loc3_ = _loc8_;
					} else if (ASCompat.toNumberField(_loc8_.Details[0], "SkinId") == skinB.Id) {
						_loc4_ = _loc8_;
					}
					if (_loc3_ != null && _loc4_ != null) {
						break;
					}
				}
			}
			if (_loc3_ != null && _loc4_ != null) {
				return ASCompat.floatToInt(_loc4_.get_Price() - _loc3_.get_Price());
			}
			if (_loc3_ != null) {
				return 1;
			}
			if (_loc4_ != null) {
				return -1;
			}
			return 0;
		});
		mDefaultSkins = new GMMap();
		_loc4_ = 0;
		_loc5_ = _loc8_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			_loc73_ = mSkinsByConstant.itemFor(Heroes[_loc6_].DefaultSkin);
			mDefaultSkins.add(_loc73_.Id, _loc73_);
		}
		var _loc77_:Array<ASAny> = ASCompat.coerce(mGameMasterJson.PlayerScale, Array);
		_loc4_ = 0;
		_loc5_ = _loc77_.length;
		while (_loc4_ < _loc5_) {
			_loc6_ = _loc4_++;
			new GMPlayerScale(_loc77_[_loc6_]);
		}
	}

	public function addChildrenToParentNodes() {
		var _loc3_ = 0;
		var _loc4_ = ASCompat.dynamicAs(null, GMMapNode);
		var _loc5_:ASAny = ASCompat.asString(null);
		var _loc6_:ASAny = ASCompat.dynamicAs(null, GMMapNode);
		var _loc1_ = 0;
		var _loc2_ = MapNodes.length;
		while (_loc1_ < _loc2_) {
			_loc3_ = _loc1_++;
			_loc4_ = MapNodes[_loc3_];
			_loc5_ = _loc4_.PrefixupParentNode;
			if (_loc5_ != null && ASCompat.toNumberField(_loc5_, "length") > 0) {
				_loc6_ = mapNodeByConstant.itemFor(_loc4_.PrefixupParentNode);
				ASCompat.dynPush(_loc6_.ChildNodes, _loc4_.Constant);
			}
		}
	}

	public function PostProcessWeaponItem() {
		var _loc3_ = 0;
		var _loc4_ = ASCompat.dynamicAs(null, GMWeaponItem);
		var _loc1_ = 0;
		var _loc2_ = WeaponItems.length;
		while (_loc1_ < _loc2_) {
			_loc3_ = _loc1_++;
			_loc4_ = WeaponItems[_loc3_];
			ASCompat.setProperty(_loc4_, "WeaponAestheticList", weaponAestheticByWeaponItemConstant.itemFor(_loc4_.Constant));
			if (_loc4_.WeaponAestheticList == null) {
				Logger.error(Std.string(_loc4_.Constant) + " doesn\'t have an aesthetic");
			}
		}
	}

	public function PostProcess(slpittests:ASAny) {
		var _loc4_ = 0;
		var _loc5_:ASAny = ASCompat.dynamicAs(null, GMStat);
		PostProcessWeaponItem();
		stat_bias = new StatVector();
		stat_BonusMultiplier = new StatVector();
		stat_MaxCap = new StatVector();
		var _loc2_ = 0;
		var _loc3_ = DBGlobal.StatNames.length;
		while (_loc2_ < _loc3_) {
			_loc4_ = _loc2_++;
			_loc5_ = statByConstant.itemFor(DBGlobal.StatNames[_loc4_]);
			if (_loc5_ == null) {
				Log.trace("Error Finding State By name " + DBGlobal.StatNames[_loc4_], {
					"fileName": "../DungeonBusters/Client/GameMasterProjectHaxe/src/gamemasterdictionary/GameMaster.hx",
					"lineNumber": 305,
					"className": "gamemasterdictionary.GameMaster",
					"methodName": "PostProcess"
				});
			} else {
				stat_BonusMultiplier.values[_loc4_] = ASCompat.toNumberField(_loc5_, "Bonus");
				stat_MaxCap.values[_loc4_] = ASCompat.toNumberField(_loc5_, "MaxCap");
			}
		}
		stat_bias.values[DBGlobal.MELEE_SPD] = 1;
		stat_bias.values[DBGlobal.SHOOT_SPD] = 1;
		stat_bias.values[DBGlobal.MAGIC_SPD] = 1;
		stat_bias.values[DBGlobal.MOVEMENT] = 1;
	}
}
