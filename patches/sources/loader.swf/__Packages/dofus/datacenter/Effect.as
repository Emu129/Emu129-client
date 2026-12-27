class dofus.datacenter.Effect extends Object
{
   var _nParam1;
   var _nParam2;
   var _nParam3;
   var _nRemainingTurn;
   var _nSpellID;
   var _nType;
   var _sParam4;
   var api;
   var _nPropability = 0;
   var _nModificator = -1;
   function Effect(mType, mParam1, mParam2, mParam3, mParam4, mRemainingTurn, mSpellID, nModificator)
   {
      super();
      this.initialize(mType,mParam1,mParam2,mParam3,mParam4,mRemainingTurn,mSpellID,nModificator);
   }
   function get type()
   {
      return this._nType;
   }
   function set probability(nProbability)
   {
      this._nPropability = nProbability;
   }
   function get probability()
   {
      return this._nPropability;
   }
   function get param1()
   {
      return this._nParam1;
   }
   function set param1(value)
   {
      this._nParam1 = value;
   }
   function get param2()
   {
      return this._nParam2;
   }
   function set param2(value)
   {
      this._nParam2 = value;
   }
   function get param3()
   {
      return this._nParam3;
   }
   function set param3(value)
   {
      this._nParam3 = value;
   }
   function get param4()
   {
      return this._sParam4;
   }
   function set param4(value)
   {
      this._sParam4 = value;
   }
   function set remainingTurn(nRremainingTurn)
   {
      this._nRemainingTurn = nRremainingTurn;
   }
   function get remainingTurn()
   {
      return this._nRemainingTurn;
   }
   function get remainingTurnStr()
   {
      return this.getTurnCountStr(true);
   }
   function get spellID()
   {
      return this._nSpellID;
   }
   function get isNothing()
   {
      return this.api.lang.getEffectText(this._nType).d == "NOTHING";
   }
   function get description()
   {
      var _loc2_ = this.api.lang.getEffectText(this._nType).d;
      var _loc3_ = [this._nParam1,this._nParam2,this._nParam3,this._sParam4];
      var _loc4_;
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      switch(this._nType)
      {
         case 10:
            _loc3_[2] = this.api.lang.getEmoteText(this._nParam3).n;
            break;
         case 165:
            _loc3_[0] = this.api.lang.getItemTypeText(this._nParam1).n;
            break;
         case 293:
         case 294:
         case 787:
            _loc3_[0] = this.api.lang.getSpellText(this._nParam1).n;
            break;
         case 601:
            _loc4_ = this.api.lang.getMapText(this._nParam2);
            _loc3_[0] = this.api.lang.getMapSubAreaText(_loc4_.sa).n;
            _loc3_[1] = _loc4_.x;
            _loc3_[2] = _loc4_.y;
            break;
         case 614:
            _loc3_[0] = this._nParam3;
            _loc3_[1] = this.api.lang.getJobText(this._nParam2).n;
            break;
         case 615:
            _loc3_[2] = this.api.lang.getJobText(this._nParam3).n;
            break;
         case 616:
         case 624:
            _loc3_[2] = this.api.lang.getSpellText(this._nParam3).n;
            break;
         case 699:
            _loc3_[0] = this.api.lang.getJobText(this._nParam1).n;
            break;
         case 628:
         case 623:
            _loc3_[2] = this.api.lang.getMonstersText(this._nParam3).n;
            break;
         case 715:
            _loc3_[0] = this.api.lang.getMonstersSuperRaceText(this._nParam1).n;
            break;
         case 716:
            _loc3_[0] = this.api.lang.getMonstersRaceText(this._nParam1).n;
            break;
         case 717:
            _loc3_[0] = this.api.lang.getMonstersText(this._nParam1).n;
            break;
         case 805:
         case 808:
         case 983:
            this._nParam3 = this._nParam3 != undefined ? this._nParam3 : 0;
            _loc5_ = String(Math.floor(this._nParam2) / 100).split(".");
            _loc6_ = Number(_loc5_[0]);
            _loc7_ = this._nParam2 - _loc6_ * 100;
            _loc8_ = String(Math.floor(this._nParam3) / 100).split(".");
            _loc9_ = Number(_loc8_[0]);
            _loc10_ = this._nParam3 - _loc9_ * 100;
            _loc3_[0] = ank.utils.PatternDecoder.getDescription(this.api.lang.getConfigText("DATE_FORMAT"),[this._nParam1,new ank.utils.ExtendedString(_loc6_ + 1).addLeftChar("0",2),new ank.utils.ExtendedString(_loc7_).addLeftChar("0",2),_loc9_,new ank.utils.ExtendedString(_loc10_).addLeftChar("0",2)]);
            break;
         case 806:
            if(this._nParam2 == undefined && this._nParam3 == undefined)
            {
               _loc3_[0] = this.api.lang.getText("NORMAL");
            }
            else
            {
               _loc3_[0] = this._nParam2 <= 6 ? (this._nParam3 <= 6 ? this.api.lang.getText("NORMAL") : this.api.lang.getText("LEAN")) : this.api.lang.getText("FAT");
            }
            break;
         case 807:
            if(this._nParam3 == undefined)
            {
               _loc3_[0] = this.api.lang.getText("NO_LAST_MEAL");
            }
            else
            {
               _loc3_[0] = this.api.lang.getItemUnicText(this._nParam3).n;
            }
            break;
         case 814:
            _loc3_[0] = this.api.lang.getItemUnicText(this._nParam3).n;
            break;
         case 950:
         case 951:
            _loc3_[2] = this.api.lang.getStateText(this._nParam3);
            break;
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_AP_COST:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_RANGE:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_RANGEABLE:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_DMG:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_HEAL:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_AP_COST:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_CAST_INTVL:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_SET_INTVL:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_CC:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_CASTOUTLINE:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_NOLINEOFSIGHT:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_MAXPERTURN:
         case dofus.managers.SpellsBoostsManager.ACTION_BOOST_SPELL_MAXPERTARGET:
            _loc3_[0] = this.api.lang.getSpellText(Number(_loc3_[0])).n;
            break;
         case 939:
         case 940:
            _loc11_ = new dofus.datacenter.Item(-1,Number(_loc3_[2]),1,0,"",0);
            _loc3_[2] = _loc11_.name;
            break;
         case 960:
            _loc3_[2] = this.api.lang.getAlignment(this._nParam3).n;
            break;
         case 999:
      }
      var _loc12_;
      var _loc13_;
      var _loc0_;
      if(this.api.lang.getEffectText(this._nType).j && this.api.kernel.OptionsManager.getOption("ViewDicesDammages"))
      {
         _loc12_ = this._sParam4.toLowerCase().split("d");
         _loc12_[1] = _loc12_[1].split("+");
         if(!(_loc12_[0] == undefined || (_loc12_[1] == undefined || (_loc12_[1][0] == undefined || _loc12_[1][0] == undefined))))
         {
            _loc13_ = "";
            _loc13_ += !(_loc12_[0] != "0" && _loc12_[1][0] != "0") ? "" : _loc12_[0] + "d" + _loc12_[1][0];
            _loc13_ += _loc12_[1][1] == "0" ? "" : (_loc13_ == "" ? "" : "+") + _loc12_[1][1];
            _loc3_[0] = _loc13_;
            var _temp_8 = _loc3_;
            var _temp_7 = _loc3_;
            _loc3_[4] = _loc0_;
            _temp_7[2] = _loc0_;
            _temp_8[1] = _loc0_;
         }
      }
      var _loc14_ = "";
      if(this._nPropability > 0 && this._nPropability != undefined)
      {
         _loc14_ += " - " + this.api.lang.getText("IN_CASE_PERCENT",[this._nPropability]) + ": ";
      }
      var _loc15_;
      if(this._nType == 666)
      {
         _loc14_ += this.api.lang.getText("DO_NOTHING");
      }
      else
      {
         _loc15_ = ank.utils.PatternDecoder.getDescription(_loc2_,_loc3_);
         if(_loc15_ == null || _loc15_ == "null")
         {
            return new String();
         }
         if(_loc15_ != undefined)
         {
            _loc14_ += _loc15_;
         }
      }
      if(this._nModificator > 0 && this.api.kernel.SpellsBoostsManager.isBoostedHealingOrDamagingEffect(this._nType))
      {
         _loc14_ += " " + this.api.lang.getText("BOOSTED_SPELLS_EFFECT_COMPLEMENT",[this._nModificator]);
      }
      var _loc16_ = this.getTurnCountStr(false);
      if(_loc16_.length == 0)
      {
         return _loc14_;
      }
      return _loc14_ + " (" + _loc16_ + ")";
   }
   function get characteristic()
   {
      return this.api.lang.getEffectText(this._nType).c;
   }
   function get operator()
   {
      return this.api.lang.getEffectText(this._nType).o;
   }
   function get element()
   {
      return this.api.lang.getEffectText(this._nType).e;
   }
   function get spellName()
   {
      return this.api.lang.getSpellText(this._nSpellID).n;
   }
   function get spellDescription()
   {
      return this.api.lang.getSpellText(this._nSpellID).d;
   }
   function get showInTooltip()
   {
      return this.api.lang.getEffectText(this._nType).t;
   }
   function initialize(mType, mParam1, mParam2, mParam3, mParam4, mRemainingTurn, mSpellID, nModificator)
   {
      this.api = _global.API;
      this._nType = Number(mType);
      this._nParam1 = !_global.isNaN(Number(mParam1)) ? Number(mParam1) : undefined;
      this._nParam2 = !_global.isNaN(Number(mParam2)) ? Number(mParam2) : undefined;
      this._nParam3 = !_global.isNaN(Number(mParam3)) ? Number(mParam3) : undefined;
      this._sParam4 = mParam4;
      this._nRemainingTurn = mRemainingTurn != undefined ? Number(mRemainingTurn) : 0;
      if(this._nRemainingTurn < 0 || this._nRemainingTurn >= 63)
      {
         this._nRemainingTurn = Number.POSITIVE_INFINITY;
      }
      this._nSpellID = Number(mSpellID);
      this._nModificator = Number(nModificator);
   }
   function getParamWithOperator(nParamID)
   {
      var _loc3_ = this.operator != "-" ? 1 : -1;
      return this["_nParam" + nParamID] * _loc3_;
   }
   function getTurnCountStr(bShowLast)
   {
      var _loc3_ = new String();
      if(this._nRemainingTurn == undefined)
      {
         return "";
      }
      if(_global.isFinite(this._nRemainingTurn))
      {
         if(this._nRemainingTurn > 1)
         {
            return String(this._nRemainingTurn) + " " + this.api.lang.getText("TURNS");
         }
         if(this._nRemainingTurn == 0)
         {
            return "";
         }
         if(bShowLast)
         {
            return this.api.lang.getText("LAST_TURN");
         }
         return String(this._nRemainingTurn) + " " + this.api.lang.getText("TURN");
      }
      return this.api.lang.getText("INFINIT");
   }
}
