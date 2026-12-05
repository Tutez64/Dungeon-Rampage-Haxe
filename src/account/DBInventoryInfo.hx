package account;

import actor.player.SkinInfo;
import brain.clock.GameClock;
import brain.event.EventComponent;
import brain.logger.Logger;
import brain.jsonRPC.JSONRPCService;
import collections.IMapIterator;
import collections.Map;
import events.BoostersParsedEvent;
import facade.DBFacade;
import gameMasterDictionary.GMHero;
import gameMasterDictionary.GMKey;
import gameMasterDictionary.GMMapNode;
import gameMasterDictionary.GMOffer;
import gameMasterDictionary.GMOfferDetail;
import gameMasterDictionary.GMSkin;
import gameMasterDictionary.GMStackable;

class DBInventoryInfo {
	public static inline final II_FIRST_MAPNODE_ID = (50150 : UInt);

	public static inline final OPEN_CHEST_AWARD_FAILED = -537;

	public static inline final OPEN_CHEST_INSUFFICIENT_COINS = -1501;

	var mDBFacade:DBFacade;

	var mAvatars:Map;

	var mItems:Map;

	var mChests:Vector<ChestInfo>;

	var mPendingChestRows:ASObject = {};

	var mKeys:Vector<KeyInfo>;

	var mStackablesByDatabaseId:Map;

	var mStackablesByStackableId:Map;

	var mBoostersByDatabaseId:Map;

	var mBoostersByStackableId:Map;

	var mPets:Map;

	var mSkins:Map;

	var mResponseCallback:ASFunction;

	var mParseErrorCallback:ASFunction;

	var mEventComponent:EventComponent;

	var mStorageLimitWeapon:UInt = 0;

	var mStorageLimitOther:UInt = 0;

	var mFirstParse:Bool = false;

	var mTotalHeroesOwned:UInt = 0;

	public function new(dbFacade:DBFacade, responseCallback:ASFunction, parseErrorCallback:ASFunction) {
		mDBFacade = dbFacade;
		mAvatars = new Map();
		mItems = new Map();
		mChests = new Vector<ChestInfo>();
		mKeys = new Vector<KeyInfo>();
		mStackablesByDatabaseId = new Map();
		mStackablesByStackableId = new Map();
		mBoostersByDatabaseId = new Map();
		mBoostersByStackableId = new Map();
		mPets = new Map();
		mSkins = new Map();
		mFirstParse = true;
		mTotalHeroesOwned = (0 : UInt);
		mResponseCallback = responseCallback;
		mParseErrorCallback = parseErrorCallback;
		mEventComponent = new EventComponent(mDBFacade);
	}

	public static function isExplainedOpenChestError(errorId:Int):Bool {
		return errorId == -537 || errorId == -1501;
	}

	public function listAllBoosters():Array<ASAny> {
		return mBoostersByStackableId.keysToArray();
	}

	public function getStackableByStackId(stackIndex:Int):StackableInfo {
		return ASCompat.coerce(mStackablesByStackableId.itemFor(stackIndex), account.StackableInfo);
	}

	public function findHighestBoosterXP():BoosterInfo {
		var _loc4_:BoosterInfo = null;
		var _loc1_:BoosterInfo = null;
		var _loc5_ = 0;
		var _loc6_ = 0;
		var _loc2_ = listAllBoosters();
		var _loc3_:String;
		if (checkNullIteratee(_loc2_))
			for (_tmp_ in 0..._loc2_.length) {
				_loc3_ = Std.string(_tmp_);
				_loc5_ = ASCompat.toInt((_loc2_ : ASAny)[ASCompat.toInt(_loc3_)]);
				_loc1_ = ASCompat.coerce(mBoostersByStackableId.itemFor(_loc5_), account.BoosterInfo);
				_loc6_ = timeTillBoosterExpire(_loc5_);
				if (_loc1_ != null && _loc1_.BuffInfo.Exp > 1 && _loc6_ > 0) {
					if (_loc4_ == null || _loc1_.BuffInfo.Exp > _loc4_.BuffInfo.Exp) {
						_loc4_ = _loc1_;
					}
				}
			}
		return _loc4_;
	}

	public function findHighestBoosterGold():BoosterInfo {
		var _loc4_:BoosterInfo = null;
		var _loc1_:BoosterInfo = null;
		var _loc5_ = 0;
		var _loc6_ = 0;
		var _loc2_ = listAllBoosters();
		var _loc3_:String;
		if (checkNullIteratee(_loc2_))
			for (_tmp_ in 0..._loc2_.length) {
				_loc3_ = Std.string(_tmp_);
				_loc5_ = ASCompat.toInt((_loc2_ : ASAny)[ASCompat.toInt(_loc3_)]);
				_loc1_ = ASCompat.coerce(mBoostersByStackableId.itemFor(_loc5_), account.BoosterInfo);
				_loc6_ = timeTillBoosterExpire(_loc5_);
				if (_loc1_ != null && _loc1_.BuffInfo.Gold > 1 && _loc6_ > 0) {
					if (_loc4_ == null || _loc1_.BuffInfo.Gold > _loc4_.BuffInfo.Gold) {
						_loc4_ = _loc1_;
					}
				}
			}
		return _loc4_;
	}

	public function timestampBooster(stackId:Int):String {
		var _loc2_:BoosterInfo = null;
		if (mBoostersByStackableId.hasKey(stackId)) {
			_loc2_ = ASCompat.coerce(mBoostersByStackableId.itemFor(stackId), account.BoosterInfo);
			if (_loc2_ != null) {
				return _loc2_.timeStamp();
			}
		}
		return "";
	}

	public function timeTillBoosterExpire(stackId:Int):Int {
		var _loc3_ = ASCompat.coerce(mBoostersByStackableId.itemFor(stackId), account.BoosterInfo);
		var _loc2_ = dateBooster((_loc3_.gmId : Int));
		return ASCompat.floatToInt(ASCompat.ASDate.getTime(_loc2_) - GameClock.getWebServerTime());
	}

	public function timeTillNextBoosterExpire():Int {
		var _loc2_:BoosterInfo = null;
		var _loc6_ = 0;
		var _loc5_ = 0;
		var _loc3_ = listAllBoosters();
		var _loc1_ = -1;
		var _loc4_:String;
		if (checkNullIteratee(_loc3_))
			for (_tmp_ in 0..._loc3_.length) {
				_loc4_ = Std.string(_tmp_);
				_loc6_ = ASCompat.toInt((_loc3_ : ASAny)[ASCompat.toInt(_loc4_)]);
				_loc2_ = ASCompat.coerce(mBoostersByStackableId.itemFor(_loc6_), account.BoosterInfo);
				_loc5_ = timeTillBoosterExpire((_loc2_.gmId : Int));
				if (_loc5_ > 0) {
					if (_loc1_ == -1 || _loc5_ < _loc1_) {
						_loc1_ = _loc5_;
					}
				}
			}
		return _loc1_;
	}

	public function dateBooster(stackId:Int):Date {
		var _loc2_ = GameClock.getWebServerDate();
		var _loc3_ = timestampBooster(stackId);
		if (_loc3_ != "") {
			return GameClock.parseW3CDTF(_loc3_, true);
		}
		return null;
	}

	@:isVar public var unequippedWeaponCount(get, never):UInt;

	public function get_unequippedWeaponCount():UInt {
		var _loc2_:IMapIterator = null;
		var _loc3_:ItemInfo = null;
		var _loc1_ = (0 : UInt);
		_loc2_ = ASCompat.reinterpretAs(mItems.iterator(), IMapIterator);
		while (_loc2_.hasNext()) {
			_loc3_ = ASCompat.coerce(_loc2_.next(), account.ItemInfo);
			if (!_loc3_.isEquipped) {
				_loc1_++;
			}
		}
		return (_loc1_ + mChests.length : UInt);
	}

	@:isVar public var numStacks(get, never):UInt;

	public function get_numStacks():UInt {
		return mStackablesByDatabaseId.size;
	}

	public function getStackCount(stackableId:UInt):UInt {
		var _loc2_ = ASCompat.coerce(mStackablesByStackableId.itemFor(stackableId), account.StackableInfo);
		return _loc2_ != null ? _loc2_.count : (0 : UInt);
	}

	public function getAvatarInfoForAvatarInstanceId(instanceId:UInt):AvatarInfo {
		return ASCompat.coerce(mAvatars.itemFor(instanceId), account.AvatarInfo);
	}

	public function getAvatarInfoForHeroType(heroType:UInt):AvatarInfo {
		var _loc3_:IMapIterator = null;
		var _loc2_:AvatarInfo = null;
		_loc3_ = ASCompat.reinterpretAs(mAvatars.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc2_ = ASCompat.coerce(_loc3_.next(), account.AvatarInfo);
			if (heroType == _loc2_.avatarType) {
				return _loc2_;
			}
		}
		return null;
	}

	function modifiersMatch(details:GMOfferDetail, itemInfo:ItemInfo):Bool {
		var _loc3_ = (0 : UInt);
		if (ASCompat.stringAsBool(details.Modifier1)) {
			_loc3_++;
		}
		if (ASCompat.stringAsBool(details.Modifier2)) {
			_loc3_++;
		}
		if (ASCompat.stringAsBool(details.Modifier3)) {
			_loc3_++;
		}
		if (_loc3_ != (itemInfo.modifiers.length : UInt)) {
			return false;
		}
		if (ASCompat.stringAsBool(details.Modifier1) && !itemInfo.hasModifier(details.Modifier1)) {
			return false;
		}
		if (ASCompat.stringAsBool(details.Modifier2) && !itemInfo.hasModifier(details.Modifier2)) {
			return false;
		}
		if (ASCompat.stringAsBool(details.Modifier3) && !itemInfo.hasModifier(details.Modifier3)) {
			return false;
		}
		return true;
	}

	public function ownsExactWeapon(details:GMOfferDetail):Bool {
		var _loc2_:IMapIterator = null;
		var _loc3_:ItemInfo = null;
		_loc2_ = ASCompat.reinterpretAs(mItems.iterator(), IMapIterator);
		while (_loc2_.hasNext()) {
			_loc3_ = ASCompat.coerce(_loc2_.next(), account.ItemInfo);
			if (details.WeaponId == _loc3_.gmId && details.WeaponPower == _loc3_.power && this.modifiersMatch(details, _loc3_)) {
				return true;
			}
		}
		return false;
	}

	public function ownsItem(infoId:UInt):Bool {
		var _loc5_:IMapIterator = null;
		var _loc6_:ItemInfo = null;
		var _loc2_:AvatarInfo = null;
		var _loc4_:PetInfo = null;
		var _loc7_:StackableInfo = null;
		var _loc3_:SkinInfo = null;
		_loc5_ = ASCompat.reinterpretAs(mItems.iterator(), IMapIterator);
		while (_loc5_.hasNext()) {
			_loc6_ = ASCompat.coerce(_loc5_.next(), account.ItemInfo);
			if (infoId == _loc6_.gmId) {
				return true;
			}
		}
		_loc7_ = ASCompat.coerce(mStackablesByStackableId.itemFor(infoId), account.StackableInfo);
		if (_loc7_ != null && _loc7_.count > 0) {
			return true;
		}
		_loc5_ = ASCompat.reinterpretAs(mAvatars.iterator(), IMapIterator);
		while (_loc5_.hasNext()) {
			_loc2_ = ASCompat.coerce(_loc5_.next(), account.AvatarInfo);
			if (infoId == _loc2_.avatarType) {
				return true;
			}
		}
		_loc5_ = ASCompat.reinterpretAs(mPets.iterator(), IMapIterator);
		while (_loc5_.hasNext()) {
			_loc4_ = ASCompat.coerce(_loc5_.next(), account.PetInfo);
			if (infoId == _loc4_.PetType) {
				return true;
			}
		}
		_loc5_ = ASCompat.reinterpretAs(mSkins.iterator(), IMapIterator);
		while (_loc5_.hasNext()) {
			_loc3_ = ASCompat.coerce(_loc5_.next(), actor.player.SkinInfo);
			if (infoId == _loc3_.skinType) {
				return true;
			}
		}
		if (mDBFacade.gameMaster.isSkinTypeADefaultSkin(infoId)) {
			return true;
		}
		return false;
	}

	public function getEquipedItemsOnAvatar(avatarInstanceId:UInt):Vector<ItemInfo> {
		var _loc3_:IMapIterator = null;
		var _loc4_:ItemInfo = null;
		var _loc2_ = new Vector<ItemInfo>();
		_loc3_ = ASCompat.reinterpretAs(mItems.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc4_ = ASCompat.dynamicAs(_loc3_.next(), ItemInfo);
			if (_loc4_.avatarId == avatarInstanceId) {
				_loc2_.push(_loc4_);
			}
		}
		return _loc2_;
	}

	public function getEquipedPetsOnAvatar(avatarInstanceId:UInt):Vector<PetInfo> {
		var _loc4_:IMapIterator = null;
		var _loc3_:PetInfo = null;
		var _loc2_ = new Vector<PetInfo>();
		_loc4_ = ASCompat.reinterpretAs(mPets.iterator(), IMapIterator);
		while (_loc4_.hasNext()) {
			_loc3_ = ASCompat.dynamicAs(_loc4_.next(), PetInfo);
			if (_loc3_.EquippedHero == avatarInstanceId) {
				_loc2_.push(_loc3_);
			}
		}
		return _loc2_;
	}

	public function getEquipedConsumablesOnAvatar(avatarInfo:AvatarInfo):Vector<StackableInfo> {
		var _loc4_:ASAny = null;
		var _loc5_:StackableInfo = null;
		var _loc2_:GMStackable = null;
		var _loc3_ = new Vector<StackableInfo>();
		if (avatarInfo.consumable1Id > 0 && avatarInfo.consumable1Count > 0) {
			_loc2_ = ASCompat.coerce(mDBFacade.gameMaster.stackableById.itemFor(avatarInfo.consumable1Id), gameMasterDictionary.GMStackable);
			_loc5_ = new StackableInfo(mDBFacade, null, _loc2_);
			_loc5_.setPropertiesAsConsumable(_loc2_.Id, (0 : UInt), avatarInfo.consumable1Count);
			_loc3_.push(_loc5_);
		}
		if (avatarInfo.consumable2Id > 0 && avatarInfo.consumable2Count > 0) {
			_loc2_ = ASCompat.coerce(mDBFacade.gameMaster.stackableById.itemFor(avatarInfo.consumable2Id), gameMasterDictionary.GMStackable);
			_loc5_ = new StackableInfo(mDBFacade, null,
				ASCompat.coerce(mDBFacade.gameMaster.stackableById.itemFor(avatarInfo.consumable2Id), gameMasterDictionary.GMStackable));
			_loc5_.setPropertiesAsConsumable(_loc2_.Id, (1 : UInt), avatarInfo.consumable2Count);
			_loc3_.push(_loc5_);
		}
		return _loc3_;
	}

	@:isVar public var highestAvatarLevel(get, never):UInt;

	public function get_highestAvatarLevel():UInt {
		var _loc1_:AvatarInfo = null;
		var _loc2_ = (0 : UInt);
		var _loc3_ = ASCompat.reinterpretAs(mAvatars.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc1_ = ASCompat.coerce(_loc3_.next(), account.AvatarInfo);
			_loc2_ = (ASCompat.floatToInt(Math.max(_loc2_, _loc1_.cloutLevel)) : UInt);
		}
		return _loc2_;
	}

	@:isVar public var items(get, never):Map;

	public function get_items():Map {
		return mItems;
	}

	@:isVar public var chests(get, never):Vector<ChestInfo>;

	public function get_chests():Vector<ChestInfo> {
		return mChests;
	}

	@:isVar public var keys(get, never):Vector<KeyInfo>;

	public function get_keys():Vector<KeyInfo> {
		return mKeys;
	}

	@:isVar public var stackables(get, never):Map;

	public function get_stackables():Map {
		return mStackablesByDatabaseId;
	}

	@:isVar public var stackablesByStackableID(get, never):Map;

	public function get_stackablesByStackableID():Map {
		return mStackablesByStackableId;
	}

	@:isVar public var avatars(get, never):Map;

	public function get_avatars():Map {
		return mAvatars;
	}

	@:isVar public var mapnodes1(get, never):Map;

	public function get_mapnodes1():Map {
		var _loc5_ = (0 : UInt);
		var _loc1_:MapnodeInfo = null;
		var _loc2_:GMMapNode = null;
		var _loc12_ = (0 : UInt);
		var _loc9_ = false;
		var _loc10_ = (0 : UInt);
		var _loc11_ = (0 : UInt);
		var _loc4_ = new Map();
		var _loc3_ = mDBFacade.dbAccountInfo.activeAvatarInfo;
		var _loc7_ = _loc3_.ogLevel;
		var _loc6_ = mDBFacade.dbAccountInfo.trophies;
		var _loc8_:ASObject = mDBFacade.dbAccountInfo.activeAvatarInfo.mapNodes;
		_loc5_ = (0 : UInt);
		while (_loc5_ < (_loc3_.mapNodes.length:UInt)) {
			_loc1_ = new MapnodeInfo();
			_loc12_ = _loc3_.mapNodes[(_loc5_ : Int)].node_id;
			if (_loc3_.mapNodes[(_loc5_ : Int)].isCompleted) {
				_loc1_.init(_loc12_, (1 : UInt));
			} else {
				_loc1_.init(_loc12_, (3 : UInt));
			}
			_loc4_.add(_loc12_, _loc1_);
			_loc5_++;
		}
		_loc5_ = (0 : UInt);
		while (_loc5_ < (mDBFacade.gameMaster.MapNodes.length:UInt)) {
			_loc2_ = mDBFacade.gameMaster.MapNodes[(_loc5_ : Int)];
			if (_loc4_.itemFor(_loc2_.Id) == null && _loc2_.LevelRequirement <= _loc7_ && _loc2_.TrophyRequirement <= _loc6_) {
				if (_loc2_.ParentNodes.length == 0) {
					_loc1_ = new MapnodeInfo();
					_loc1_.init(_loc2_.Id, (2 : UInt));
					_loc4_.add(_loc2_.Id, _loc1_);
				} else {
					_loc9_ = false;
					_loc10_ = (0 : UInt);
					while (_loc10_ < (_loc3_.mapNodes.length:UInt) && !_loc9_) {
						_loc11_ = (0 : UInt);
						while (_loc11_ < (_loc2_.ParentNodes.length:UInt) && !_loc9_) {
							if (ASCompat.toNumberField(_loc2_.ParentNodes[(_loc11_ : Int)], "Id") == _loc3_.mapNodes[(_loc10_ : Int)].node_id) {
								_loc9_ = true;
							}
							_loc11_++;
						}
						_loc10_++;
					}
					if (_loc9_) {
						_loc1_ = new MapnodeInfo();
						_loc1_.init(_loc2_.Id, (2 : UInt));
						_loc4_.add(_loc2_.Id, _loc1_);
					}
				}
			}
			_loc5_++;
		}
		return _loc4_;
	}

	@:isVar public var pets(get, never):Map;

	public function get_pets():Map {
		return mPets;
	}

	public function getTotalHeroesOwned():UInt {
		return mTotalHeroesOwned;
	}

	public function parseJson(accountJson:ASObject) {
		if (ASCompat.toBool(accountJson.account_avatars)) {
			parseAvatars(accountJson.account_avatars);
		}
		if (ASCompat.toBool(accountJson.account_items)) {
			parseItems(accountJson.account_items);
		}
		if (ASCompat.toBool(accountJson.account_chests)) {
			parseChests(accountJson.account_chests);
		}
		if (ASCompat.toBool(accountJson)) {
			parseKeys(accountJson);
		}
		if (ASCompat.toBool(accountJson.account_stackables)) {
			parseStackables(accountJson.account_stackables);
		}
		if (ASCompat.toBool(accountJson.buckets_weapon)) {
			mStorageLimitWeapon = (ASCompat.toInt(accountJson.buckets_weapon) : UInt);
		}
		if (ASCompat.toBool(accountJson.buckets_other)) {
			mStorageLimitOther = (ASCompat.toInt(accountJson.buckets_other) : UInt);
		}
		if (ASCompat.toBool(accountJson.account_pets)) {
			parsePetInfo(accountJson.account_pets);
		}
		if (ASCompat.toBool(accountJson.account_skins)) {
			parseSkinInfo(accountJson.account_skins);
		}
		if (ASCompat.toBool(accountJson.account_boosters)) {
			parseBoosters(accountJson.account_boosters);
		}
		mFirstParse = false;
		mTotalHeroesOwned = mAvatars.size;
	}

	function parseAvatars(avatarsJson:ASObject) {
		var _loc2_:AvatarInfo = null;
		var _loc4_ = (0 : UInt);
		mAvatars.clear();
		var _loc3_:Array<ASAny> = ASCompat.dynamicAs(avatarsJson, Array);
		_loc4_ = (0 : UInt);
		while (_loc4_ < (_loc3_.length:UInt)) {
			_loc2_ = new AvatarInfo(mDBFacade, _loc3_[(_loc4_ : Int)], mResponseCallback);
			mAvatars.add(_loc2_.id, _loc2_);
			_loc4_++;
		}
	}

	function parseItems(itemsJson:ASObject) {
		var _loc4_:ItemInfo = null;
		var _loc2_ = (0 : UInt);
		var _loc3_ = mItems.keysToArray();
		mItems.clear();
		var _loc5_:Array<ASAny> = ASCompat.dynamicAs(itemsJson, Array);
		_loc2_ = (0 : UInt);
		while (_loc2_ < (_loc5_.length:UInt)) {
			_loc4_ = new ItemInfo(mDBFacade, _loc5_[(_loc2_ : Int)]);
			if (!mFirstParse && _loc3_.indexOf(_loc5_[(_loc2_ : Int)].id) == -1) {
				_loc4_.isNew = true;
			}
			mItems.add(_loc4_.databaseId, _loc4_);
			_loc2_++;
		}
	}

	function parseChests(chestsJson:ASObject) {
		var _loc6_:UInt;
		var __ax4_iter_358:Vector<UInt>;
		var _loc9_ = (0 : UInt);
		var _loc8_ = false;
		var _loc4_:ASObject = {};
		var _loc3_:ChestInfo;
		final __ax4_iter_357 = mChests;
		if (checkNullIteratee(__ax4_iter_357))
			for (_tmp_ in __ax4_iter_357) {
				_loc3_ = _tmp_;
				__ax4_iter_358 = _loc3_.databaseIds;
				if (checkNullIteratee(__ax4_iter_358))
					for (_tmp_ in __ax4_iter_358) {
						_loc6_ = _tmp_;
						_loc4_[Std.string(_loc6_)] = true;
					}
			}
		mChests.splice(0, (mChests.length : UInt));
		var _loc7_ = ((ASCompat.dynamicAs(chestsJson, Array) : Array<ASAny>)).slice(0);
		ASCompat.ASArray.sortOn(_loc7_, ["chest_id", "id"], [16, 16]);
		var _loc2_:ChestInfo = null;
		var _loc5_:ASObject;
		if (checkNullIteratee(_loc7_))
			for (_tmp_ in _loc7_) {
				_loc5_ = _tmp_;
				_loc9_ = ASCompat.asUint(_loc5_.id);
				_loc8_ = !mFirstParse && !ASCompat.toBool(_loc4_[Std.string(_loc9_)]);
				if (_loc2_ != null && _loc2_.gmId == ASCompat.asUint(_loc5_.chest_id) && !_loc2_.isFull) {
					_loc2_.addDatabaseId(_loc9_);
				} else {
					_loc2_ = new ChestInfo(mDBFacade, _loc5_);
					mChests.push(_loc2_);
				}
				if (_loc8_) {
					_loc2_.isNew = true;
				}
			}
	}

	public function getChestStack(gmChestId:UInt):ChestInfo {
		var _loc2_:ChestInfo;
		final __ax4_iter_359 = mChests;
		if (checkNullIteratee(__ax4_iter_359))
			for (_tmp_ in __ax4_iter_359) {
				_loc2_ = _tmp_;
				if (_loc2_.gmId == gmChestId) {
					return _loc2_;
				}
			}
		return null;
	}

	public function removeChestRow(chestRowId:UInt) {
		var _loc2_ = (0 : UInt);
		_loc2_ = (0 : UInt);
		while (_loc2_ < (mChests.length:UInt)) {
			if (mChests[(_loc2_ : Int)].containsDatabaseId(chestRowId)) {
				if (!mChests[(_loc2_ : Int)].removeDatabaseId(chestRowId)) {
					mChests.splice((_loc2_ : Int), (1 : UInt));
				}
				return;
			}
			_loc2_++;
		}
	}

	public function chestCountOfType(gmChestId:UInt):UInt {
		var _loc2_ = (0 : UInt);
		var _loc3_:ChestInfo;
		final __ax4_iter_360 = mChests;
		if (checkNullIteratee(__ax4_iter_360))
			for (_tmp_ in __ax4_iter_360) {
				_loc3_ = _tmp_;
				if (_loc3_.gmId == gmChestId) {
					_loc2_ += _loc3_.count;
				}
			}
		return _loc2_;
	}

	public function hasRoomToOpenChest(gmChestId:UInt):Bool {
		return isThereEmptySpaceInWeaponStorage() || chestCountOfType(gmChestId) % 99 == 1;
	}

	public function hasRoomForChest(gmChestId:UInt):Bool {
		var _loc2_:ChestInfo;
		final __ax4_iter_361 = mChests;
		if (checkNullIteratee(__ax4_iter_361))
			for (_tmp_ in __ax4_iter_361) {
				_loc2_ = _tmp_;
				if (_loc2_.gmId == gmChestId && !_loc2_.isFull) {
					return true;
				}
			}
		return isThereEmptySpaceInWeaponStorage();
	}

	function parseKeys(accountsJson:ASObject) {
		var _loc6_:KeyInfo = null;
		var _loc4_ = (0 : UInt);
		var _loc5_ = (0 : UInt);
		var _loc2_ = (0 : UInt);
		mKeys.splice(0, (mKeys.length : UInt));
		var _loc3_ = mDBFacade.gameMaster.Keys;
		_loc4_ = (0 : UInt);
		while (_loc4_ < (_loc3_.length:UInt)) {
			_loc5_ = _loc3_[(_loc4_ : Int)].OfferId;
			_loc2_ = (0 : UInt);
			switch (_loc4_) {
				case 0:
					_loc2_ = (ASCompat.toInt(accountsJson.basic_keys) : UInt);

				case 1:
					_loc2_ = (ASCompat.toInt(accountsJson.uncommon_keys) : UInt);

				case 2:
					_loc2_ = (ASCompat.toInt(accountsJson.rare_keys) : UInt);

				case 3:
					_loc2_ = (ASCompat.toInt(accountsJson.legendary_keys) : UInt);
			}
			_loc6_ = new KeyInfo(ASCompat.coerce(mDBFacade.gameMaster.keysByOfferId.itemFor(_loc5_), gameMasterDictionary.GMKey),
				ASCompat.coerce(mDBFacade.gameMaster.offerById.itemFor(_loc5_), gameMasterDictionary.GMOffer), _loc2_);
			mKeys.push(_loc6_);
			_loc4_++;
		}
	}

	function parseStackables(stackablesJson:ASObject) {
		var _loc5_:StackableInfo = null;
		var _loc4_ = (0 : UInt);
		var _loc2_ = mStackablesByDatabaseId.keysToArray();
		mStackablesByDatabaseId.clear();
		mStackablesByStackableId.clear();
		var _loc3_:Array<ASAny> = ASCompat.dynamicAs(stackablesJson, Array);
		_loc4_ = (0 : UInt);
		while (_loc4_ < (_loc3_.length:UInt)) {
			_loc5_ = new StackableInfo(mDBFacade, _loc3_[(_loc4_ : Int)]);
			if (!mFirstParse && _loc2_.indexOf(_loc3_[(_loc4_ : Int)].id) == -1) {
				_loc5_.isNew = true;
			}
			mStackablesByDatabaseId.add(_loc5_.databaseId, _loc5_);
			mStackablesByStackableId.add(_loc5_.gmId, _loc5_);
			_loc4_++;
		}
	}

	function parseBoosters(boostersJson:ASObject) {
		var _loc2_:BoosterInfo = null;
		var _loc3_ = (0 : UInt);
		var _loc5_ = mBoostersByDatabaseId.keysToArray();
		mBoostersByDatabaseId.clear();
		mBoostersByStackableId.clear();
		var _loc4_:Array<ASAny> = ASCompat.dynamicAs(boostersJson, Array);
		_loc3_ = (0 : UInt);
		while (_loc3_ < (_loc4_.length:UInt)) {
			_loc2_ = new BoosterInfo(mDBFacade, _loc4_[(_loc3_ : Int)]);
			if (!mFirstParse && _loc5_.indexOf(_loc4_[(_loc3_ : Int)].id) == -1) {
				_loc2_.isNew = true;
			}
			mBoostersByDatabaseId.add(_loc2_.databaseId, _loc2_);
			mBoostersByStackableId.add(_loc2_.gmId, _loc2_);
			_loc3_++;
		}
		mDBFacade.eventManager.dispatchEvent(new BoostersParsedEvent("BoostersParsedEvent_BOOSTERS_PARSED_UPDATE"));
	}

	function parsePetInfo(petsJson:ASObject) {
		var _loc3_:PetInfo = null;
		var _loc4_ = (0 : UInt);
		var _loc5_ = mPets.keysToArray();
		mPets.clear();
		var _loc2_:Array<ASAny> = ASCompat.dynamicAs(petsJson, Array);
		_loc4_ = (0 : UInt);
		while (_loc4_ < (_loc2_.length:UInt)) {
			_loc3_ = new PetInfo(mDBFacade, _loc2_[(_loc4_ : Int)]);
			if (!mFirstParse && _loc5_.indexOf(_loc2_[(_loc4_ : Int)].id) == -1) {
				_loc3_.isNew = true;
			}
			mPets.add(_loc3_.databaseId, _loc3_);
			_loc4_++;
		}
	}

	function parseSkinInfo(skinsJson:ASObject) {
		var _loc3_:SkinInfo = null;
		var _loc4_ = (0 : UInt);
		mSkins.clear();
		var _loc2_:Array<ASAny> = ASCompat.dynamicAs(skinsJson, Array);
		_loc4_ = (0 : UInt);
		while (_loc4_ < (_loc2_.length:UInt)) {
			_loc3_ = new SkinInfo(mDBFacade, _loc2_[(_loc4_ : Int)]);
			mSkins.add(_loc3_.skinType, _loc3_);
			_loc4_++;
		}
	}

	public function openChest(chestInstanceId:UInt, forHeroId:UInt, forHeroSkinId:UInt, responseFinishedCallback:ASFunction = null,
			errorCallback:ASFunction = null) {
		var rpcFunc:ASFunction;
		if (!beginChestRequest(chestInstanceId)) {
			return;
		}
		rpcFunc = JSONRPCService.getFunction("OpenChest", mDBFacade.rpcRoot + "account");
		rpcFunc(mDBFacade.dbAccountInfo.id, chestInstanceId, mDBFacade.validationToken, forHeroId, forHeroSkinId, function(param1:ASAny) {
			ASCompat.deleteProperty(mPendingChestRows, Std.string(chestInstanceId));
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback(chestInstanceId, param1);
			}
		}, function(param1:Error) {
			ASCompat.deleteProperty(mPendingChestRows, Std.string(chestInstanceId));
			if (!isExplainedOpenChestError(param1.errorID)) {
				mParseErrorCallback(param1);
			}
			if (errorCallback != null) {
				errorCallback(param1);
			}
		});
	}

	public function dropChest(chestInstanceId:UInt, responseFinishedCallback:ASFunction = null, errorCallback:ASFunction = null) {
		var rpcFunc:ASFunction;
		if (!beginChestRequest(chestInstanceId)) {
			return;
		}
		rpcFunc = JSONRPCService.getFunction("DropChest", mDBFacade.rpcRoot + "account");
		rpcFunc(mDBFacade.dbAccountInfo.id, chestInstanceId, mDBFacade.validationToken, function(param1:ASAny) {
			ASCompat.deleteProperty(mPendingChestRows, Std.string(chestInstanceId));
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback(chestInstanceId, param1);
			}
		}, function(param1:Error) {
			ASCompat.deleteProperty(mPendingChestRows, Std.string(chestInstanceId));
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	function beginChestRequest(chestRowId:UInt):Bool {
		if (ASCompat.toBool(mPendingChestRows[Std.string(chestRowId)])) {
			Logger.warn("Ignoring a repeated request for chest row " + chestRowId + " while one is pending");
			return false;
		}
		mPendingChestRows[Std.string(chestRowId)] = true;
		return true;
	}

	public function isChestRequestPending(chestRowId:UInt):Bool {
		return mPendingChestRows[Std.string(chestRowId)] == true;
	}

	public function canThisAvatarEquipThisItem(avatarInfo:AvatarInfo, itemInfo:ItemInfo):Bool {
		if (avatarInfo == null) {
			return false;
		}
		if (itemInfo == null) {
			return false;
		}
		if (!canAvatarEquipThisMasterType(avatarInfo, itemInfo.gmWeaponItem.MasterType)) {
			return false;
		}
		if (avatarInfo.levelForWeaponComparison < itemInfo.requiredLevel) {
			return false;
		}
		return true;
	}

	public function canAvatarEquipThisMasterType(avatarInfo:AvatarInfo, masterType:String):Bool {
		return avatarInfo.gmHero.AllowedWeapons.hasKey(masterType);
	}

	public function recalculateWeaponPowers(responseFinishedCallback:ASFunction = null, errorCallback:ASFunction = null) {
		var itemInfo:ItemInfo;
		var rpcFunc:ASFunction;
		var iter = ASCompat.reinterpretAs(mItems.iterator(), IMapIterator);
		var itemIds:Array<ASAny> = [];
		while (iter.hasNext()) {
			itemInfo = ASCompat.coerce(iter.next(), account.ItemInfo);
			itemIds.push(itemInfo.databaseId);
		}
		rpcFunc = JSONRPCService.getFunction("RecalculateWeaponPowers", mDBFacade.rpcRoot + "inventorymanager");
		rpcFunc(mDBFacade.dbAccountInfo.id, itemIds, mDBFacade.validationToken, function(param1:ASAny) {
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback(param1);
			}
		}, function(param1:Error) {
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	public function equipItemOnAvatar(avatarInstanceId:UInt, itemInstanceId:UInt, equipSlot:UInt, responseFinishedCallback:ASFunction = null,
			errorCallback:ASFunction = null) {
		var rpcFunc = JSONRPCService.getFunction("equipItemOnAvatar", mDBFacade.rpcRoot + "avatarmanager");
		rpcFunc(mDBFacade.dbAccountInfo.id, avatarInstanceId, itemInstanceId, equipSlot, mDBFacade.validationToken, function(param1:ASAny) {
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback();
			}
		}, function(param1:Error) {
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	public function unequipItemOffAvatar(itemInfo:InventoryBaseInfo, responseFinishedCallback:ASFunction = null, errorCallback:ASFunction = null) {
		var rpcFunc:ASFunction;
		if (!itemInfo.isEquipped) {
			Logger.error("Trying to unequip an item that is not currently equipped.");
			if (errorCallback != null) {
				errorCallback(new Error("Trying to unequip an item that is not currently equipped.", -1));
			}
			return;
		}
		rpcFunc = JSONRPCService.getFunction("unequipItemOffAvatar", mDBFacade.rpcRoot + "avatarmanager");
		rpcFunc(mDBFacade.dbAccountInfo.id, itemInfo.databaseId, mDBFacade.validationToken, function(param1:ASAny) {
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback();
			}
		}, function(param1:Error) {
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	public function equipConsumableOnAvatar(avatarInstanceId:UInt, stackableId:UInt, equipSlot:UInt, swapping:Bool = false,
			responseFinishedCallback:ASFunction = null, errorCallback:ASFunction = null) {
		var rpcFunc = JSONRPCService.getFunction("equipConsumableOnAvatar", mDBFacade.rpcRoot + "avatarmanager");
		rpcFunc(mDBFacade.dbAccountInfo.id, avatarInstanceId, stackableId, equipSlot, swapping, mDBFacade.validationToken, function(param1:ASAny) {
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback();
			}
		}, function(param1:Error) {
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	public function unequipConsumableOffAvatar(avatarInstanceId:UInt, stackableId:UInt, equipSlot:UInt, responseFinishedCallback:ASFunction = null,
			errorCallback:ASFunction = null) {
		var rpcFunc = JSONRPCService.getFunction("unequipConsumableOffAvatar", mDBFacade.rpcRoot + "avatarmanager");
		rpcFunc(mDBFacade.dbAccountInfo.id, avatarInstanceId, stackableId, equipSlot, mDBFacade.validationToken, function(param1:ASAny) {
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback();
			}
		}, function(param1:Error) {
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	public function canEquipThisConsumable(avatarInfo:AvatarInfo, equipSlot:UInt, consumableId:UInt):Bool {
		var _loc4_ = true;
		if (equipSlot == 0) {
			if (avatarInfo.consumable2Id > 0 && avatarInfo.consumable2Count > 0) {
				_loc4_ = avatarInfo.consumable2Id != consumableId;
			}
		} else if (equipSlot == 1) {
			if (avatarInfo.consumable1Id > 0 && avatarInfo.consumable1Count > 0) {
				_loc4_ = avatarInfo.consumable1Id != consumableId;
			}
		}
		return _loc4_;
	}

	public function equipPetOnAvatar(avatarInstanceId:UInt, petId:UInt, responseFinishedCallback:ASFunction = null, errorCallback:ASFunction = null) {
		var rpcFunc = JSONRPCService.getFunction("equipPetOnAvatar", mDBFacade.rpcRoot + "avatarmanager");
		rpcFunc(mDBFacade.dbAccountInfo.id, avatarInstanceId, petId, mDBFacade.validationToken, function(param1:ASAny) {
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback();
			}
		}, function(param1:Error) {
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	public function unequipPet(petInfo:PetInfo, responseFinishedCallback:ASFunction = null, errorCallback:ASFunction = null) {
		var rpcFunc:ASFunction;
		if (!petInfo.isEquipped) {
			Logger.error("Trying to unequip a pet that is not currently equipped.");
			if (errorCallback != null) {
				errorCallback(new Error("Trying to unequip a pet that is not currently equipped.", -1));
			}
			return;
		}
		rpcFunc = JSONRPCService.getFunction("unEquipPet", mDBFacade.rpcRoot + "avatarmanager");
		rpcFunc(mDBFacade.dbAccountInfo.id, petInfo.databaseId, mDBFacade.validationToken, function(param1:ASAny) {
			mResponseCallback(param1);
			if (responseFinishedCallback != null) {
				responseFinishedCallback();
			}
		}, function(param1:Error) {
			mParseErrorCallback(param1);
			if (errorCallback != null) {
				errorCallback();
			}
		});
	}

	public function numberOfEmptySlotsInWeaponStorage():UInt {
		return mStorageLimitWeapon - unequippedWeaponCount;
	}

	public function isThereEmptySpaceInWeaponStorage():Bool {
		return unequippedWeaponCount < mStorageLimitWeapon;
	}

	@:isVar public var storageLimitWeapon(get, never):UInt;

	public function get_storageLimitWeapon():UInt {
		return mStorageLimitWeapon;
	}

	public function isEquippableByAnyOwnedAvatar(itemInfo:ItemInfo):Bool {
		var _loc3_:IMapIterator = null;
		var _loc2_:AvatarInfo = null;
		_loc3_ = ASCompat.reinterpretAs(mAvatars.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc2_ = ASCompat.coerce(_loc3_.next(), account.AvatarInfo);
			if (this.canThisAvatarEquipThisItem(_loc2_, itemInfo)) {
				return true;
			}
		}
		return false;
	}

	@:isVar public var hasNewEquippableItems(get, never):Bool;

	public function get_hasNewEquippableItems():Bool {
		var _loc3_:IMapIterator = null;
		var _loc4_:ItemInfo = null;
		var _loc5_:StackableInfo = null;
		var _loc1_:PetInfo = null;
		_loc3_ = ASCompat.reinterpretAs(mItems.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc4_ = ASCompat.coerce(_loc3_.next(), account.ItemInfo);
			if (_loc4_.isNew && this.isEquippableByAnyOwnedAvatar(_loc4_)) {
				return true;
			}
		}
		_loc3_ = ASCompat.reinterpretAs(mStackablesByStackableId.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc5_ = ASCompat.coerce(_loc3_.next(), account.StackableInfo);
			if (_loc5_.isNew) {
				return true;
			}
		}
		_loc3_ = ASCompat.reinterpretAs(mPets.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc1_ = ASCompat.coerce(_loc3_.next(), account.PetInfo);
			if (_loc1_.isNew) {
				return true;
			}
		}
		var _loc2_:ChestInfo;
		final __ax4_iter_362 = mChests;
		if (checkNullIteratee(__ax4_iter_362))
			for (_tmp_ in __ax4_iter_362) {
				_loc2_ = _tmp_;
				if (_loc2_.isNew) {
					return true;
				}
			}
		return false;
	}

	public function markItemsNotNew() {
		var _loc3_:IMapIterator = null;
		var _loc4_:ItemInfo = null;
		var _loc5_:StackableInfo = null;
		var _loc1_:PetInfo = null;
		_loc3_ = ASCompat.reinterpretAs(mItems.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc4_ = ASCompat.coerce(_loc3_.next(), account.ItemInfo);
			_loc4_.isNew = false;
		}
		_loc3_ = ASCompat.reinterpretAs(mStackablesByStackableId.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc5_ = ASCompat.coerce(_loc3_.next(), account.StackableInfo);
			_loc5_.isNew = false;
		}
		_loc3_ = ASCompat.reinterpretAs(mPets.iterator(), IMapIterator);
		while (_loc3_.hasNext()) {
			_loc1_ = ASCompat.coerce(_loc3_.next(), account.PetInfo);
			_loc1_.isNew = false;
		}
		var _loc2_:ChestInfo;
		final __ax4_iter_363 = mChests;
		if (checkNullIteratee(__ax4_iter_363))
			for (_tmp_ in __ax4_iter_363) {
				_loc2_ = _tmp_;
				_loc2_.isNew = false;
			}
	}

	public function getSkinsForHero(gmHero:GMHero, offerBySkinId:Map):Vector<GMSkin> {
		var skin:GMSkin;
		var offer:GMOffer;
		var result = new Vector<GMSkin>();
		final __ax4_iter_364 = mDBFacade.gameMaster.Skins;
		if (checkNullIteratee(__ax4_iter_364))
			for (_tmp_ in __ax4_iter_364) {
				skin = _tmp_;
				if (skin.ForHero == gmHero.Constant) {
					offer = ASCompat.coerce(offerBySkinId.itemFor(skin.Id), gameMasterDictionary.GMOffer);
					if (!isSkinExpired(skin, offer)) {
						result.push(skin);
					}
				}
			}
		ASCompat.ASVector.sort(result, function(param1:GMSkin, param2:GMSkin):Int {
			return (param1.Id - param2.Id:Int);
		});
		return result;
	}

	public function isSkinExpired(skin:GMSkin, offer:GMOffer):Bool {
		var _loc7_ = ASCompat.ASDate.getTime(GameClock.date);
		var _loc4_ = false;
		var _loc3_:Float = 0;
		var _loc6_ = false;
		var _loc5_:Float = 0;
		if (offer != null) {
			_loc4_ = offer.VisibleDate != null || offer.StartDate != null;
			if (_loc4_) {
				_loc3_ = offer.VisibleDate != null ? ASCompat.ASDate.getTime(offer.VisibleDate) : ASCompat.ASDate.getTime(offer.StartDate);
			}
			_loc6_ = offer.EndDate != null || offer.SoldOutDate != null;
			if (_loc6_) {
				_loc5_ = offer.SoldOutDate != null ? ASCompat.ASDate.getTime(offer.SoldOutDate) : ASCompat.ASDate.getTime(offer.EndDate);
			}
		}
		if (doesPlayerOwnSkin(skin.Id) || (offer != null && !_loc4_ || _loc3_ <= _loc7_ && (!_loc6_ || _loc5_ > _loc7_))) {
			return false;
		}
		return true;
	}

	public function doesPlayerOwnSkin(skinId:UInt):Bool {
		return mSkins.hasKey(skinId) || mDBFacade.gameMaster.isSkinTypeADefaultSkin(skinId);
	}

	public function getSkinInfo(skinId:UInt):SkinInfo {
		if (mSkins.hasKey(skinId)) {
			return ASCompat.coerce(mSkins.itemFor(skinId), actor.player.SkinInfo);
		}
		return null;
	}

	public function getDefaultSkinForHero(gmHero:GMHero):GMSkin {
		var _loc2_ = mDBFacade.gameMaster.getSkinByConstant(gmHero.DefaultSkin);
		if (_loc2_ == null) {
			Logger.error("Unable to find default skin for hero type: " + gmHero.Id);
		}
		return _loc2_;
	}

	public function canShowInfiniteIsland():Bool {
		var _loc1_ = ASCompat.coerce(mapnodes1.itemFor(50150), account.MapnodeInfo);
		return _loc1_ != null;
	}
}
