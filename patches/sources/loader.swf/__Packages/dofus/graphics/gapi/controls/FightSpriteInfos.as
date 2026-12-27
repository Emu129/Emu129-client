class dofus.graphics.gapi.controls.FightSpriteInfos extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // Fiche du combattant survolé, comme dans Dofus Retro (EMU129-137) : états en images, résistances fixes et en
   // pourcentage, valeurs suivies pendant l'affichage
   var _lblAP;
   var _lblDodgeAP;
   var _lblDodgeMP;
   var _lblLP;
   var _lblLevel;
   var _lblMP;
   var _lblName;
   var _lblRes;
   var _lblStates;
   var _ldrSprite;
   var _oSprite;
   var addToQueue;
   var api;
   static var CLASS_NAME = "FightSpriteInfos";
   static var STATE_COUNT = 5;
   // Caractéristiques des effets, dans l'ordre des résistances reçues : neutre, terre, feu, eau, air, esquives PA et PM
   static var RESISTANCE_CHARACTERISTICS = [37,33,34,35,36,27,28];
   static var ELEMENTS = ["Neutral","Earth","Fire","Water","Air"];
   static var STATES_ICON_FILE = dofus.Constants.CLIPS_PATH + "statesicons.swf";
   function FightSpriteInfos()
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
   function update(oData)
   {
      this.removeSpriteListeners();
      this._oSprite = oData;
      this.addSpriteListeners();
      this.initData();
   }
   function destroy()
   {
      this.removeSpriteListeners();
   }
   function addListeners()
   {
      this._ldrSprite.addEventListener("initialization",this);
      this._ldrSprite.addEventListener("complete",this);
      var _loc2_ = 1;
      while(_loc2_ <= STATE_COUNT)
      {
         this["_ldrState" + _loc2_].addEventListener("initialization",this);
         _loc2_ = _loc2_ + 1;
      }
      this.addSpriteListeners();
   }
   function addSpriteListeners()
   {
      this._oSprite.addEventListener("apChanged",this);
      this._oSprite.addEventListener("mpChanged",this);
      this._oSprite.addEventListener("lpChanged",this);
      this._oSprite.addEventListener("statesChanged",this);
   }
   function removeSpriteListeners()
   {
      this._oSprite.removeEventListener("apChanged",this);
      this._oSprite.removeEventListener("mpChanged",this);
      this._oSprite.removeEventListener("lpChanged",this);
      this._oSprite.removeEventListener("statesChanged",this);
   }
   function initTexts()
   {
      this._lblRes.text = this.api.lang.getText("RESISTANCES");
      this._lblStates.text = this.api.lang.getText("STATES");
   }
   function initData()
   {
      this._lblName.text = this._oSprite.name;
      this._lblLevel.text = this.api.lang.getText("LEVEL") + " " + this._oSprite.Level;
      this._ldrSprite.contentPath = this._oSprite.artworkFile;
      this.showPoints();
      this.showResistances();
      this.showStates();
   }
   function showPoints()
   {
      this._lblLP.text = !_global.isNaN(this._oSprite.LP) ? String(this._oSprite.LP) : "";
      this._lblAP.text = !_global.isNaN(this._oSprite.AP) ? String(Math.max(0,this._oSprite.AP)) : "";
      this._lblMP.text = !_global.isNaN(this._oSprite.MP) ? String(Math.max(0,this._oSprite.MP)) : "";
   }
   function lpChanged()
   {
      this.showPoints();
   }
   function apChanged()
   {
      this.showPoints();
   }
   function mpChanged()
   {
      this.showPoints();
   }
   function statesChanged()
   {
      this.showStates();
   }
   // Avec les effets en cours sur le combattant, comme dans Dofus Retro (EMU129-150)
   function getResistances()
   {
      var aValues = this._oSprite.resistances.concat();
      var aEffects = this._oSprite.EffectsManager.getEffects();
      var i = 0;
      while(i < aEffects.length)
      {
         var j = 0;
         while(j < RESISTANCE_CHARACTERISTICS.length)
         {
            if(aEffects[i].characteristic == RESISTANCE_CHARACTERISTICS[j])
            {
               aValues[j] = Number(aValues[j]) + Number(aEffects[i].getParamWithOperator(1));
            }
            j++;
         }
         i++;
      }
      return aValues;
   }
   function showResistances()
   {
      var _loc2_ = this.getResistances();
      // Seuls les personnages ont des résistances fixes (EMU129-61)
      var _loc3_ = this._oSprite.fixedResistances;
      var _loc4_ = _loc3_.length == ELEMENTS.length && this.api.kernel.OptionsManager.getOption("ShowFixRes");
      var _loc5_ = 0;
      var _loc6_;
      while(_loc5_ < ELEMENTS.length)
      {
         _loc6_ = "_lbl" + ELEMENTS[_loc5_];
         this[_loc6_]._visible = _loc4_;
         this[_loc6_ + "Fix"]._visible = _loc4_;
         this[_loc6_ + "Center"]._visible = !_loc4_;
         this.showResistance(this[_loc6_ + (!_loc4_ ? "Center" : "")],_loc2_[_loc5_],"%");
         if(_loc4_)
         {
            this.showResistance(this[_loc6_ + "Fix"],_loc3_[_loc5_],"");
         }
         _loc5_ = _loc5_ + 1;
      }
      this._lblDodgeAP.text = (_loc2_[5] != undefined ? _loc2_[5] : "0") + "%";
      this._lblDodgeMP.text = (_loc2_[6] != undefined ? _loc2_[6] : "0") + "%";
   }
   function showResistance(lblValue, sValue, sUnit)
   {
      var _loc5_ = sValue != undefined ? Number(sValue) : 0;
      if(_loc5_ > 0)
      {
         lblValue.styleName = "GreenLeftExtraSmallLabel";
      }
      else
      {
         lblValue.styleName = _loc5_ >= 0 ? "BrownLeftExtraSmallLabel" : "DarkRedLeftExtraSmallLabel";
      }
      lblValue.text = _loc5_ + sUnit;
   }
   function showStates()
   {
      var _loc2_ = [];
      var _loc3_ = this._oSprite.states;
      for(var k in _loc3_)
      {
         if(_loc3_[k] == true && this.api.lang.getStateIsDisplayedBanner(Number(k)))
         {
            _loc2_.push(Number(k));
         }
      }
      _loc2_.sort(Array.NUMERIC);
      var _loc4_ = 1;
      var _loc5_;
      var _loc6_;
      while(_loc4_ <= STATE_COUNT)
      {
         _loc5_ = _loc2_[_loc4_ - 1];
         _loc6_ = this["_ldrState" + _loc4_];
         this["_lblState" + _loc4_].text = _loc5_ != undefined ? this.api.lang.getStateShortText(_loc5_) : "";
         _loc6_.stateID = _loc5_;
         if(_loc6_.loaded)
         {
            this.showStateIcon(_loc6_);
         }
         else if(_loc5_ != undefined)
         {
            _loc6_.contentPath = STATES_ICON_FILE;
         }
         _loc4_ = _loc4_ + 1;
      }
   }
   function showStateIcon(ldrState)
   {
      ldrState.content._mcState.removeMovieClip();
      if(ldrState.stateID != undefined)
      {
         ldrState.content.attachMovie("State_" + ldrState.stateID,"_mcState",1);
      }
   }
   function initialization(oEvent)
   {
      if(oEvent.target != this._ldrSprite)
      {
         this.showStateIcon(oEvent.target);
         return undefined;
      }
      var _loc3_ = oEvent.target.content;
      var _loc4_ = _loc3_._mcMask;
      _loc3_._x = - _loc4_._x;
      _loc3_._y = - _loc4_._y;
      this._ldrSprite._xscale = 10000 / _loc4_._xscale;
      this._ldrSprite._yscale = 10000 / _loc4_._yscale;
   }
   function complete()
   {
      var ref = this;
      this._ldrSprite.content.stringCourseColor = function(mc, z)
      {
         ref.applyColor(mc,z);
      };
   }
   function applyColor(mc, nZone)
   {
      var _loc4_ = this._oSprite["color" + nZone];
      if(_loc4_ == -1 || _loc4_ == undefined)
      {
         return undefined;
      }
      var _loc5_ = new Color(mc);
      _loc5_.setTransform({ra:0,ga:0,ba:0,rb:(_loc4_ & 0xFF0000) >> 16,gb:(_loc4_ & 0xFF00) >> 8,bb:_loc4_ & 0xFF});
   }
}
