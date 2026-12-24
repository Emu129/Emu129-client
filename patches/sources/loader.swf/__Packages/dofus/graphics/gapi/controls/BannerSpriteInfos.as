class dofus.graphics.gapi.controls.BannerSpriteInfos extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _lblAP;
   var _lblAir;
   var _lblAverageDamages;
   var _lblDodgeAP;
   var _lblDodgeMP;
   var _lblEarth;
   var _lblFire;
   var _lblLP;
   var _lblLevel;
   var _lblMP;
   var _lblName;
   var _lblNeutral;
   var _lblRes;
   var _lblWater;
   var _ldrSprite;
   var _oSprite;
   var addToQueue;
   var attachMovie;
   var getNextHighestDepth;
   static var CLASS_NAME = "BannerSpriteInfos";
   static var RESISTANCE_LABELS = ["_lblNeutral","_lblEarth","_lblFire","_lblWater","_lblAir"];
   static var FIXED_RESISTANCES_OFFSET_Y = 5;
   function BannerSpriteInfos()
   {
      super();
   }
   function set data(oData)
   {
      this._oSprite = oData;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initData});
   }
   function addListeners()
   {
      this._ldrSprite.addEventListener("initialization",this);
      this._ldrSprite.addEventListener("complete",this);
   }
   function initTexts()
   {
      this._lblRes.text = this.api.lang.getText("RESISTANCES");
   }
   function initData()
   {
      this._lblName.text = this._oSprite.name;
      this._lblLevel.text = this.api.lang.getText("LEVEL") + " " + this._oSprite.Level;
      this._lblLP.text = !_global.isNaN(this._oSprite.LP) ? this._oSprite.LP : "";
      this._lblAP.text = !_global.isNaN(this._oSprite.AP) ? String(Math.max(0,this._oSprite.AP)) : "";
      this._lblMP.text = !_global.isNaN(this._oSprite.MP) ? String(Math.max(0,this._oSprite.MP)) : "";
      this._lblAverageDamages.text = this._oSprite.averageDamages;
      this._ldrSprite.contentPath = this._oSprite.artworkFile;
      var _loc2_ = this._oSprite.resistances;
      this.showResistances(_loc2_);
      this._lblDodgeAP.text = _loc2_[5] != undefined ? _loc2_[5] + "%" : "0%";
      this._lblDodgeMP.text = _loc2_[6] != undefined ? _loc2_[6] + "%" : "0%";
   }
   function showResistances(aPercents)
   {
      // Résistances fixes sous les pourcentages, comme dans Dofus Retro (EMU129-61) ; seuls les personnages en ont
      var _loc3_ = this._oSprite.fixedResistances;
      var _loc4_ = _loc3_.length == RESISTANCE_LABELS.length && this.api.kernel.OptionsManager.getOption("ShowFixRes");
      var _loc5_ = 0;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      while(_loc5_ < RESISTANCE_LABELS.length)
      {
         _loc6_ = this[RESISTANCE_LABELS[_loc5_]];
         _loc6_.text = (aPercents[_loc5_] != undefined ? aPercents[_loc5_] : "0") + "%";
         if(_loc4_)
         {
            _loc6_._y -= FIXED_RESISTANCES_OFFSET_Y;
            _loc6_.styleName = this.getResistanceStyle(aPercents[_loc5_]);
            _loc7_ = "_lblFixed" + _loc5_;
            _loc8_ = this.attachMovie("Label",_loc7_,this.getNextHighestDepth(),{_x:_loc6_._x,_y:_loc6_._y + FIXED_RESISTANCES_OFFSET_Y * 2,styleName:this.getResistanceStyle(_loc3_[_loc5_]),text:_loc3_[_loc5_]});
            _loc8_.setSize(_loc6_.width,_loc6_.height);
         }
         _loc5_ = _loc5_ + 1;
      }
   }
   function getResistanceStyle(nValue)
   {
      if(Number(nValue) > 0)
      {
         return "GreenLeftExtraSmallLabel";
      }
      return Number(nValue) >= 0 ? "BrownLeftExtraSmallLabel" : "RedLeftExtraSmallLabel";
   }
   function applyColor(mc, zone)
   {
      var _loc4_ = 0;
      switch(zone)
      {
         case 1:
            _loc4_ = this._oSprite.color1;
            break;
         case 2:
            _loc4_ = this._oSprite.color2;
            break;
         case 3:
            _loc4_ = this._oSprite.color3;
      }
      if(_loc4_ == -1 || _loc4_ == undefined)
      {
         return undefined;
      }
      var _loc5_ = (_loc4_ & 0xFF0000) >> 16;
      var _loc6_ = (_loc4_ & 0xFF00) >> 8;
      var _loc7_ = _loc4_ & 0xFF;
      var _loc8_ = new Color(mc);
      var _loc9_ = new Object();
      _loc9_ = {ra:0,ga:0,ba:0,rb:_loc5_,gb:_loc6_,bb:_loc7_};
      _loc8_.setTransform(_loc9_);
   }
   function initialization(oEvent)
   {
      var _loc3_ = oEvent.target.content;
      var _loc4_ = _loc3_._mcMask;
      _loc3_._x = - _loc4_._x;
      _loc3_._y = - _loc4_._y;
      this._ldrSprite._xscale = 10000 / _loc4_._xscale;
      this._ldrSprite._yscale = 10000 / _loc4_._yscale;
   }
   function complete(oEvent)
   {
      var ref = this;
      this._ldrSprite.content.stringCourseColor = function(mc, z)
      {
         ref.applyColor(mc,z);
      };
   }
}
