class dofus.datacenter.Mount extends Object
{
   var _aEffects;
   var _lang;
   var _nChevauchorGfxID;
   var _nPods;
   var _sEffects;
   var _sName;
   var _sOwnerName;
   var isMine;
   var chevauchorGfxFile;
   var customColor1;
   var customColor2;
   var customColor3;
   var dispatchEvent;
   var fecondable;
   var fecondation;
   var gfxFile;
   var level;
   var maturity;
   var maturityMax;
   var modelID;
   var mountable;
   var newBorn;
   var sex;
   var wild;
   var useCustomColor = false;
   static var MAX_LEVEL = 100;
   // Endurance et amour nécessaires à la fécondité, et bornes de la sérénité moyenne
   static var READY_THRESHOLD = 7500;
   static var SERENITY_NEUTRAL_RANGE = 2000;
   function Mount(nModelID, nChevauchorGfxID, bNewBorn)
   {
      super();
      mx.events.EventDispatcher.initialize(this);
      this.newBorn = bNewBorn;
      this.modelID = nModelID;
      this._lang = _global.API.lang.getMountText(this.modelID);
      this.gfxFile = dofus.Constants.CLIPS_PERSOS_PATH + this._lang.g + ".swf";
      this.chevauchorGfxID = nChevauchorGfxID;
   }
   function set name(value)
   {
      this._sName = value;
      this.dispatchEvent({type:"nameChanged",name:value});
   }
   function get name()
   {
      return this._sName;
   }
   function set pods(value)
   {
      this._nPods = value;
      this.dispatchEvent({type:"podsChanged",pods:value});
   }
   function get pods()
   {
      return this._nPods;
   }
   function get label()
   {
      return this._lang.n;
   }
   function get modelName()
   {
      return this._lang.n;
   }
   function get gfxID()
   {
      return this._lang.g;
   }
   // Petite image de la monture, à ses couleurs (EMU129-145)
   function get iconFile()
   {
      return dofus.Constants.GUILDS_MINI_PATH + this._lang.g + ".swf";
   }
   function get ownerName()
   {
      return this._sOwnerName == undefined || this._sOwnerName == "-1" ? _global.API.lang.getText("UNKNOWN_OWNER") : this._sOwnerName;
   }
   function set ownerName(sOwnerName)
   {
      this._sOwnerName = sOwnerName;
   }
   // Colore une zone d'une image de la monture ; l'image appelle elle-même cette fonction
   function paint(mcImage)
   {
      var ref = this;
      mcImage.applyRideColor = function(mcZone, nZone)
      {
         var nColor = Number(ref["color" + nZone]);
         if(_global.isNaN(nColor) || nColor == -1)
         {
            return undefined;
         }
         new Color(mcZone).setTransform({ra:0,ga:0,ba:0,rb:nColor >> 16 & 0xFF,gb:nColor >> 8 & 0xFF,bb:nColor & 0xFF});
      };
   }
   function set chevauchorGfxID(nID)
   {
      this._nChevauchorGfxID = nID;
      this.chevauchorGfxFile = dofus.Constants.CHEVAUCHOR_PATH + nID + ".swf";
   }
   function get chevauchorGfxID()
   {
      return this._nChevauchorGfxID;
   }
   function get color1()
   {
      if(!_global.isNaN(this.customColor1))
      {
         return this.customColor1;
      }
      return this._lang.c1;
   }
   function get color2()
   {
      if(!_global.isNaN(this.customColor2))
      {
         return this.customColor2;
      }
      return this._lang.c2;
   }
   function get color3()
   {
      if(!_global.isNaN(this.customColor3))
      {
         return this.customColor3;
      }
      return this._lang.c3;
   }
   function get mature()
   {
      return this.maturity == this.maturityMax && (this.maturity != undefined && this.maturityMax != undefined);
   }
   function get effects()
   {
      return dofus.datacenter.Item.getItemDescriptionEffects(this._aEffects);
   }
   function setEffects(compressedData)
   {
      this._sEffects = compressedData;
      this._aEffects = new Array();
      var _loc3_ = compressedData.split(",");
      var _loc4_ = 0;
      var _loc5_;
      while(_loc4_ < _loc3_.length)
      {
         _loc5_ = _loc3_[_loc4_].split("#");
         _loc5_[0] = _global.parseInt(_loc5_[0],16);
         _loc5_[1] = _loc5_[1] != "0" ? _global.parseInt(_loc5_[1],16) : undefined;
         _loc5_[2] = _loc5_[2] != "0" ? _global.parseInt(_loc5_[2],16) : undefined;
         _loc5_[3] = _loc5_[3] != "0" ? _global.parseInt(_loc5_[3],16) : undefined;
         _loc5_[4] = _loc5_[4];
         this._aEffects.push(_loc5_);
         _loc4_ = _loc4_ + 1;
      }
   }
   // Infobulle de Dofus Retro (EMU129-145) : nom, race, niveau, expérience, énergie et effets
   function getToolTip()
   {
      var oLang = _global.API.lang;
      var sText = this.name + " (" + this.modelName + ") - " + oLang.getText("LEVEL_SMALL") + " " + this.level + "\n";
      if(this.level < MAX_LEVEL)
      {
         sText += "\n" + oLang.getText("EXPERIMENT") + " : " + this.format(this.xp) + " / " + this.format(this.xpMax);
      }
      sText += "\n" + oLang.getText("ENERGY") + " : " + this.format(this.energy) + " / " + this.format(this.energyMax);
      var eaEffects = this.effects;
      if(eaEffects.length > 0)
      {
         sText += "\n";
      }
      var i = 0;
      while(i < eaEffects.length)
      {
         sText += "\n" + eaEffects[i].description;
         i = i + 1;
      }
      return sText;
   }
   function format(nValue)
   {
      return new ank.utils.ExtendedString(nValue).addMiddleChar(_global.API.lang.getConfigText("THOUSAND_SEPARATOR"),3);
   }
}
