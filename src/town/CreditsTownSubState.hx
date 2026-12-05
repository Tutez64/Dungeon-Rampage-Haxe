package town;

import brain.assetRepository.AssetLoader;
import brain.event.EventListeners;
import brain.render.tweens.Linear;
import brain.render.tweens.TweenHandle;
import facade.DBFacade;
import facade.Locale;
import flash.display.Bitmap;
import flash.display.BitmapData;
import flash.events.MouseEvent;
import flash.filesystem.File;
import flash.filesystem.FileStream;
import flash.geom.Matrix;
import flash.text.TextField;
import flash.text.TextFormat;

class CreditsTownSubState extends TownSubState {
	static inline final SCROLL_SPEED = (250 : UInt);

	static inline final BITMAP_SCALE = (2 : UInt);

	static inline final BOTTOM_OF_THE_SCREEN_Y = (603 : UInt);

	static inline final KICKSTARTER_BACKER_HEADER_STRING = "Kickstarters Backers!";

	public static inline final NAME = "CreditsTownSubState";

	static final Headers:Vector<String> = Vector.ofArray([
		"Dungeon Rampage\'s Revivalist",
		"Gamebreaking Studios",
		"Original Developers",
		"Additional Help",
		"Special Thanks",
		"Additional Thanks",
		"Kickstarters Backers!"
	]);

	var mHeaderLines:Vector<Int> = new Vector();

	var mTween:TweenHandle;

	var mFile:File;

	var mFileStream:FileStream;

	var mFileContents:String;

	var mHeaderFormat:TextFormat;

	var mDevFormat:TextFormat;

	var mBitMapData:BitmapData;

	var mBitMapMatrix:Matrix;

	var mBitMapCreator:Bitmap;

	var mCreditsBitMap:Bitmap;

	public function new(dbFacade:DBFacade, townStateMachine:TownStateMachine) {
		super(dbFacade, townStateMachine, "CreditsTownSubState");
	}

	override function setupState() {
		super.setupState();
		mHeaderFormat = new TextFormat();
		mHeaderFormat.color = 16711680;
		mHeaderFormat.bold = true;
		mHeaderFormat.size = 40;
		mDevFormat = new TextFormat();
		mDevFormat.size = 20;
	}

	override public function enterState() {
		super.enterState();
		mFile = AssetLoader.resolveFile("Resources/credits.txt");
		mFileStream = new FileStream();
		mFileStream.open(mFile, flash.filesystem.FileMode.READ);
		mFileContents = mFileStream.readUTFBytes(mFileStream.bytesAvailable);
		mFileStream.close();
		mTownStateMachine.townHeader.showCloseButton(true);
		mTownStateMachine.townHeader.title = Locale.getString("CREDITS_HEADER");
		ASCompat.setProperty((mRootMovieClip : ASAny).label, "text", mFileContents);
		ASCompat.setProperty((mRootMovieClip : ASAny).label, "selectable", false);
		ASCompat.setProperty((mRootMovieClip : ASAny).label, "autoSize", "center");
		applyHeaderFormatting();
		mCreditsBitMap = textFieldToBitmap(ASCompat.coerce((mRootMovieClip : ASAny).label, flash.text.TextField));
		mRootMovieClip.addChild(mCreditsBitMap);
		ASCompat.setProperty((mRootMovieClip : ASAny).label, "visible", false);
		mCreditsBitMap.y = 603 + 100;
		mCreditsBitMap.x = ASCompat.toNumberField((mRootMovieClip : ASAny).label, "x");
		mTween = mDBFacade.mTween.tweenMaxTo(mCreditsBitMap, 250, {
			"y": 603 - ASCompat.toNumberField((mRootMovieClip : ASAny).label, "height"),
			"ease": Linear.easeNone,
			"onComplete": onTweenCompleted
		});
		EventListeners.add(mRoot, "mouseUp", resumeAutoScroll);
		EventListeners.add(mRoot, "mouseWheel", onScrollWheel);
		EventListeners.add(mRoot, "mouseDown", stopAutoScroll);
		super.resetHeaderLinks();
		super.setupHeaderLinks();
		mDBFacade.menuNavigationController.pushNewLayer("CREDITS_MENU", mTownStateMachine.townHeader.determineCallback,
			mTownStateMachine.townHeader.closeButton, mTownStateMachine.townHeader.closeButton);
	}

	function textFieldToBitmap(tf:TextField):Bitmap {
		mBitMapData = new BitmapData(ASCompat.floatToInt(tf.width * 2), ASCompat.floatToInt(tf.height * 2), true, (0 : UInt));
		mBitMapMatrix = new Matrix();
		mBitMapMatrix.scale(2, 2);
		mBitMapData.draw(tf, mBitMapMatrix, null, null, null, true);
		mBitMapCreator = new Bitmap(mBitMapData, "auto", true);
		mBitMapCreator.scaleX = mBitMapCreator.scaleY = 1 / 2;
		return mBitMapCreator;
	}

	function applyHeaderFormatting() {
		var _loc7_:String;
		var __ax4_iter_143:Vector<String>;
		var _loc6_ = 0;
		var _loc4_:String = null;
		var _loc8_ = 0;
		var _loc9_ = 0;
		var _loc11_ = 0;
		var _loc10_:Array<ASAny> = (cast mFileContents.split("\n"));
		mHeaderLines.length = 0;
		var _loc5_ = 0;
		_loc6_ = 0;
		while (_loc6_ < _loc10_.length) {
			_loc4_ = _loc10_[_loc6_];
			if (_loc4_.indexOf("Kickstarters Backers!") != -1) {
				_loc5_ = _loc6_;
			}
			__ax4_iter_143 = Headers;
			if (checkNullIteratee(__ax4_iter_143))
				for (_tmp_ in __ax4_iter_143) {
					_loc7_ = _tmp_;
					if (_loc4_.indexOf(_loc7_) != -1) {
						mHeaderLines.push(_loc6_);
					}
				}
			_loc6_++;
		}
		var _loc3_ = _loc5_;
		_loc8_ = 0;
		while (_loc8_ < mHeaderLines.length) {
			if (mHeaderLines[_loc8_] > _loc3_) {
				_loc3_ = mHeaderLines[_loc8_];
			}
			_loc8_++;
		}
		var _loc1_ = new Vector<Int>((_loc3_ + 1 : UInt));
		var _loc2_ = new Vector<Int>((_loc3_ + 1 : UInt));
		_loc9_ = 0;
		while (_loc9_ <= _loc3_) {
			_loc1_[_loc9_] = ASCompat.toInt((mRootMovieClip : ASAny).label.getLineOffset(_loc9_));
			_loc2_[_loc9_] = ASCompat.toInt((mRootMovieClip : ASAny).label.getLineLength(_loc9_));
			_loc9_++;
		}
		_loc9_ = 0;
		while (_loc9_ <= _loc5_) {
			(mRootMovieClip : ASAny).label.setTextFormat(mDevFormat, _loc1_[_loc9_], _loc1_[_loc9_] + _loc2_[_loc9_]);
			_loc9_++;
		}
		_loc8_ = 0;
		while (_loc8_ < mHeaderLines.length) {
			_loc11_ = mHeaderLines[_loc8_];
			(mRootMovieClip : ASAny).label.setTextFormat(mHeaderFormat, _loc1_[_loc11_], _loc1_[_loc11_] + _loc2_[_loc11_]);
			_loc8_++;
		}
	}

	function onScrollWheel(event:MouseEvent) {
		if (event.delta > 0) {
			mDBFacade.mTween.reverseTween(mTween);
		} else if (event.delta < 0) {
			mDBFacade.mTween.playTween(mTween);
		}
	}

	function resumeAutoScroll(event:MouseEvent) {
		mDBFacade.mTween.resumeTween(mTween);
	}

	function stopAutoScroll(event:MouseEvent) {
		mDBFacade.mTween.pauseTween(mTween);
	}

	function onTweenCompleted() {
		mDBFacade.steamAchievementsHelper.unlockAchievement("WATCH_CREDITS");
	}

	override public function exitState() {
		mDBFacade.menuNavigationController.popLayer("CREDITS_MENU");
		super.exitState();
		EventListeners.remove(mRoot, "mouseDown", stopAutoScroll);
		EventListeners.remove(mRoot, "mouseUp", resumeAutoScroll);
		EventListeners.remove(mRoot, "mouseWheel", onScrollWheel);
		mBitMapData.dispose();
		mRootMovieClip.removeChild(mCreditsBitMap);
		mBitMapData = null;
		mBitMapMatrix = null;
		mBitMapCreator = null;
		mCreditsBitMap = null;
		mFile = null;
		mFileStream = null;
		mFileContents = null;
		if (mTween != null) {
			mDBFacade.mTween.killTween(mTween);
		}
	}

	override public function destroy() {
		mHeaderLines = null;
		mHeaderFormat = null;
		mDevFormat = null;
		super.destroy();
	}
}
