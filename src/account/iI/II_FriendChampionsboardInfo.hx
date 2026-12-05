package account.iI;

import collections.Map;
import json.JsonCodec;

class II_FriendChampionsboardInfo {
	public var nodeIdToScore:Map;

	public var nodeIdToActiveSkin:Map;

	var mNodeIdToFriendInfoJson:Map;

	public function new(friendLeaderboardJson:ASObject) {
		nodeIdToScore = new Map();
		nodeIdToActiveSkin = new Map();
		mNodeIdToFriendInfoJson = new Map();
		updateMapNodeScore(friendLeaderboardJson);
	}

	public function updateMapNodeScore(friendLeaderboardJson:ASObject) {
		nodeIdToScore.add(friendLeaderboardJson.mapnode_id, friendLeaderboardJson.score);
		nodeIdToActiveSkin.add(friendLeaderboardJson.mapnode_id, friendLeaderboardJson.active_skin);
		mNodeIdToFriendInfoJson.add(friendLeaderboardJson.mapnode_id, friendLeaderboardJson);
	}

	public function getWeaponsForNodeId(nodeId:UInt):Array<Dynamic> {
		var _loc3_:ASObject = null;
		var _loc2_ = new Array<Dynamic>();
		if (mNodeIdToFriendInfoJson.hasKey(nodeId)) {
			_loc3_ = mNodeIdToFriendInfoJson.itemFor(nodeId);
			_loc2_.push(_loc3_.weapon1 != null ? JsonCodec.decode(_loc3_.weapon1) : null);
			_loc2_.push(_loc3_.weapon2 != null ? JsonCodec.decode(_loc3_.weapon2) : null);
			_loc2_.push(_loc3_.weapon3 != null ? JsonCodec.decode(_loc3_.weapon3) : null);
		}
		return _loc2_;
	}
}
