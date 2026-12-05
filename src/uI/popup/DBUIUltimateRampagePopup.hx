package uI.popup;

import brain.assetRepository.SwfAsset;
import brain.utils.TextUtil;
import facade.DBFacade;
import facade.Locale;

class DBUIUltimateRampagePopup extends DBUIPopup {
	static inline final SWF_PATH = "Resources/Art2D/UI/db_UI_map.swf";

	static inline final POPUP_CLASS_NAME = "ultimate_rampage_popup";

	public function new(dbFacade:DBFacade) {
		var _loc3_ = Locale.getString("INFINITE_MAP_POPUP_TITLE");
		var _loc2_ = Locale.getString("INFINITE_MAP_POPUP_MESSAGE");
		super(dbFacade, "ULTIMATE_RAMPAGE_POPUP", _loc3_, _loc2_);
	}

	override function setupUI(swfAsset:SwfAsset, titleText:String, content:ASAny, allowClose:Bool, closeCallback:ASFunction) {
		super.setupUI(swfAsset, titleText, content, allowClose, closeCallback);
		Locale.setText(ASCompat.coerce((mPopup : ASAny).message_label1, flash.text.TextField), "INFINITE_MAP_POPUP_MESSAGE_LABEL_1");
		Locale.setText(ASCompat.coerce((mPopup : ASAny).message_label2, flash.text.TextField), "INFINITE_MAP_POPUP_MESSAGE_LABEL_2");
		Locale.setText(ASCompat.coerce((mPopup : ASAny).message_label3, flash.text.TextField), "INFINITE_MAP_POPUP_MESSAGE_LABEL_3");
		Locale.setText(ASCompat.coerce((mPopup : ASAny).message_label4, flash.text.TextField), "INFINITE_MAP_POPUP_MESSAGE_LABEL_4", null, 1.55);
		TextUtil.fitToField(ASCompat.coerce((mPopup : ASAny).message_label4, flash.text.TextField));
	}

	override function getClassName():String {
		return "ultimate_rampage_popup";
	}

	override function getSwfPath():String {
		return "Resources/Art2D/UI/db_UI_map.swf";
	}
}
