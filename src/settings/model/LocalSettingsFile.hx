package settings.model;

import brain.logger.Logger;
import flash.filesystem.File;
import flash.filesystem.FileStream;

class LocalSettingsFile {
	static inline final FILE_NAME = "settings.json";

	public function new() {}

	static function resolveFile():File {
		return File.applicationStorageDirectory.resolvePath("settings.json");
	}

	public function read():ASObject {
		var __finallyReturn0:ASObject;
		var _loc3_:String = null;
		var _loc4_:ASObject = null;
		var _loc1_ = resolveFile();
		if (!_loc1_.exists) {
			return null;
		}
		var _loc2_ = new FileStream();
		{
			var __finallyReturn0:ASObject;
			try {
				try {
					_loc2_.open(_loc1_, flash.filesystem.FileMode.READ);
					_loc3_ = _loc2_.readUTFBytes(_loc2_.bytesAvailable);
				} catch (error:Dynamic) {
					Logger.warn("Could not read settings.json, falling back to defaults: " + ASCompat.asError(error).message);
					{
						__finallyReturn0 = null;
						{
							_loc2_.close();
						};
						return __finallyReturn0;
					};
				};
			} catch (__finallyError1:Dynamic) {
				{
					_loc2_.close();
				};
				ASCompat.rethrowKeepingStack(__finallyError1);
				throw __finallyError1;
			};
			{
				_loc2_.close();
			};
		}
		try {
			_loc4_ = haxe.Json.parse(_loc3_);
			if (_loc4_ != null) {
				return _loc4_;
			}
		} catch (parseError:Dynamic) {
			Logger.warn("Could not parse settings.json, falling back to defaults: " + ASCompat.asError(parseError).message);
		}
		return null;
	}

	public function write(blob:ASObject) {
		#if cpp
		modding.ModSettings.written(blob);
		#end
		var _loc2_ = new FileStream();
		{
			try {
				try {
					_loc2_.open(resolveFile(), flash.filesystem.FileMode.WRITE);
					_loc2_.writeUTFBytes(haxe.Json.stringify(blob));
				} catch (error:Dynamic) {
					Logger.error("Could not write settings.json: " + ASCompat.asError(error).message);
				};
			} catch (__finallyError0:Dynamic) {
				{
					_loc2_.close();
				};
				ASCompat.rethrowKeepingStack(__finallyError0);
				throw __finallyError0;
			};
			{
				_loc2_.close();
			};
		}
	}
}
