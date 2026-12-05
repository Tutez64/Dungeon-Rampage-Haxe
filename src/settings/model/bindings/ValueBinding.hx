package settings.model.bindings;

class ValueBinding implements ISettingBinding {
	var mValue:ASAny;

	public function new(initial:ASAny) {
		mValue = initial;
	}

	public function read():ASAny {
		return mValue;
	}

	public function write(value:ASAny) {
		mValue = value;
	}

	public function writeInitial(value:ASAny) {
		mValue = value;
	}

	public function destroy() {}
}
