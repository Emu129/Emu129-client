class dofus.datacenter.Item extends Object
{
   var _aEffectZones;
   var _aEffects;
   var _bCanBeExchange;
   var _bIsSkineable;
   var _bIsLock;
   var _itemDateId;
   var _itemFavorite;
   var _itemLevel;
   var _itemName;
   var _itemPrice;
   var _itemType;
   var _itemWeight;
   var _nID;
   var _nLivingXp;
   var _nMood;
   var _nPosition;
   var _nPrice;
   var _nPriceMultiplicator;
   var _nQuantity;
   var _nRealType;
   var _nRealUnicId;
   var _nRemainingHours;
   var _nSkin;
   var _nUnicID;
   var _oUnicInfos;
   var _sEffects;
   var _sSearchText;
   var _sGfx;
   var _sRealGfx;
   var api;
   static var LEVEL_STEP = [0,10,21,33,46,60,75,91,108,126,145,165,186,208,231,255,280,306,333,361];
   static var DATE_ID = 0;
   // Marque d'un objet favori, parmi les effets de l'objet (Dofus Retro)
   static var FAVORITE_EFFECT = 2155;
   static var SOUL_STONE_EFFECT = 623;
   // Amulettes, armes, anneaux, ceintures, bottes, coiffes et capes
   static var ENHANCEABLE_SUPERTYPES = [false,true,true,true,true,true,false,false,false,false,true,true];
   function Item(nID, nUnicID, nQuantity, nPosition, sEffects, nPrice, nSkin, nMood)
   {
      super();
      this.initialize(nID,nUnicID,nQuantity,nPosition,sEffects,nPrice,nSkin,nMood);
   }
   function get label()
   {
      return this._nQuantity <= 1 ? undefined : this._nQuantity;
   }
   function get ID()
   {
      return this._nID;
   }
   function get unicID()
   {
      return this._nUnicID;
   }
   function get compressedEffects()
   {
      return this._sEffects;
   }
   function set Quantity(value)
   {
      if(_global.isNaN(Number(value)))
      {
         return;
      }
      this._nQuantity = Number(value);
   }
   function get Quantity()
   {
      return this._nQuantity;
   }
   function set remainingHours(nRemainingHours)
   {
      this._nRemainingHours = nRemainingHours;
   }
   function get remainingHours()
   {
      return this._nRemainingHours;
   }
   function set position(value)
   {
      if(_global.isNaN(Number(value)))
      {
         return;
      }
      this._nPosition = Number(value);
   }
   function get position()
   {
      return this._nPosition;
   }
   function set priceMultiplicator(value)
   {
      if(_global.isNaN(Number(value)))
      {
         return;
      }
      this._nPriceMultiplicator = Number(value);
   }
   function get priceMultiplicator()
   {
      return this._nPriceMultiplicator;
   }
   function get name()
   {
      return ank.utils.PatternDecoder.getDescription(this.api.lang.fetchString(this._oUnicInfos.n),this.api.lang.getItemUnicStringText());
   }
   // Ce que compare la recherche : le nom, et les monstres d'une pierre d'âme pleine
   function get searchText()
   {
      if(this._sSearchText == undefined)
      {
         var sText = this.name;
         for(var k in this._aEffects)
         {
            if(this._aEffects[k][0] == SOUL_STONE_EFFECT)
            {
               sText += "|" + this.api.lang.getMonstersText(Number(this._aEffects[k][3])).n;
            }
         }
         this._sSearchText = dofus.utils.TextSearch.normalize(sText);
      }
      return this._sSearchText;
   }
   function get isLock()
   {
      return this._bIsLock == true;
   }
   // Effets possibles du modèle, montrés par la fiche à la place de ceux de l'exemplaire
   function get baseEffects()
   {
      return getItemDescriptionEffects(dofus.utils.ItemStatistics.getBaseEffects(this._nUnicID));
   }
   // Un objet qu'une forgemagie peut changer : ses effets se comparent à ceux de son modèle
   function get isEnhanceable()
   {
      return !this.isCeremonial && this._nLivingXp == undefined && !this.isAssociate && dofus.graphics.gapi.controls.inventory.ItemFilter.isEquipment(this) && ENHANCEABLE_SUPERTYPES[this.superType] == true;
   }
   function get skinCount()
   {
      return LEVEL_STEP.length;
   }
   function get canBeFavorite()
   {
      return this.ID != 0 && !this.isCeremonial && dofus.graphics.gapi.controls.inventory.ItemFilter.isEquipment(this);
   }
   // Petite image du coin d'une case et de la fiche de l'objet
   function get cornerIconFile()
   {
      if(this.api.kernel.OptionsManager.getOption("HideInventoryItemsCornerIcon"))
      {
         return "";
      }
      if(this.isLock)
      {
         return "Favorite";
      }
      if(this._sRealGfx != undefined)
      {
         return "Ceremonial";
      }
      return this.canBeExchange != false ? "" : "Chaine_Lock";
   }
   function get description()
   {
      var _loc2_ = this.api.lang.getItemTypeText(this.type).n;
      var _loc3_ = "";
      var _loc4_;
      if(this.isFromItemSet)
      {
         _loc4_ = new dofus.datacenter.ItemSet(this.itemSetID);
         _loc3_ = "<u>" + _loc4_.name + " (" + this.api.lang.getText("ITEM_TYPE") + " : " + _loc2_ + ")</u>\n";
      }
      else
      {
         _loc3_ = "<u>" + this.api.lang.getText("ITEM_TYPE") + " : " + _loc2_ + "</u>\n";
      }
      return _loc3_ + ank.utils.PatternDecoder.getDescription(this.api.lang.fetchString(this._oUnicInfos.d),this.api.lang.getItemUnicStringText());
   }
   function get type()
   {
      if(this._nRealType)
      {
         return this._nRealType;
      }
      return Number(this._oUnicInfos.t);
   }
   function set type(nType)
   {
      this._nRealType = nType;
   }
   function get realType()
   {
      return Number(this._oUnicInfos.t);
   }
   function get enhanceable()
   {
      return !!this._oUnicInfos.fm;
   }
   function get style()
   {
      // Objet d'apparat (« ce » dans la lang, comme sur Dofus Retro) : nom et infobulle en mauve.
      if(this.isCeremonial)
      {
         return "Ceremonial";
      }
      if(this.isFromItemSet)
      {
         return "ItemSet";
      }
      if(this.isEthereal)
      {
         return "Ethereal";
      }
      return "";
   }
   function get needTwoHands()
   {
      return this._oUnicInfos.tw == true;
   }
   function get isCeremonial()
   {
      return this._oUnicInfos.ce == true;
   }
   function get isEthereal()
   {
      return this._oUnicInfos.et == true;
   }
   function get isHidden()
   {
      return this._oUnicInfos.h == true;
   }
   function get etherealResistance()
   {
      var _loc2_;
      if(this.isEthereal)
      {
         for(var k in this._aEffects)
         {
            _loc2_ = this._aEffects[k];
            if(_loc2_[0] == 812)
            {
               return new dofus.datacenter.Effect(_loc2_[0],_loc2_[1],_loc2_[2],_loc2_[3]);
            }
         }
      }
      return new Array();
   }
   function get isFromItemSet()
   {
      return this._oUnicInfos.s != undefined;
   }
   function get itemSetID()
   {
      return this._oUnicInfos.s;
   }
   function get typeText()
   {
      return this.api.lang.getItemTypeText(this.type);
   }
   function get superType()
   {
      return this.typeText.t;
   }
   function get superTypeText()
   {
      return this.api.lang.getItemSuperTypeText(this.superType);
   }
   function get iconFile()
   {
      return dofus.Constants.ITEMS_PATH + this.type + "/" + this.gfx + ".swf";
   }
   function get effects()
   {
      var aShown = [];
      var i = 0;
      while(i < this._aEffects.length)
      {
         if(this._aEffects[i][0] != FAVORITE_EFFECT)
         {
            aShown.push(this._aEffects[i]);
         }
         i = i + 1;
      }
      var aEffects = getItemDescriptionEffects(aShown);
      if(this.ID > 0 && this.isEnhanceable)
      {
         var aBase = dofus.utils.ItemStatistics.getBaseEffects(this._nUnicID);
         i = 0;
         while(i < aEffects.length)
         {
            dofus.utils.ItemStatistics.compare(aEffects[i],aBase);
            i = i + 1;
         }
      }
      return aEffects;
   }
   function get visibleEffects()
   {
      return getItemDescriptionEffects(this._aEffects,true);
   }
   function get canUse()
   {
      return this._oUnicInfos.u != undefined ? true : false;
   }
   function get canTarget()
   {
      return this._oUnicInfos.ut != undefined ? true : false;
   }
   function get canDestroy()
   {
      return this.superType != 14 && !this.isCursed;
   }
   function get canDrop()
   {
      return this.superType != 14 && !this.isCursed;
   }
   function get canMoveToShortut()
   {
      return this.canUse == true || this.canTarget == true;
   }
   function get level()
   {
      return Number(this._oUnicInfos.l);
   }
   function get gfx()
   {
      if(this._sGfx)
      {
         return this._sGfx;
      }
      return this._oUnicInfos.g;
   }
   function set gfx(sGfx)
   {
      this._sGfx = sGfx;
   }
   function get realGfx()
   {
      return this._sRealGfx;
   }
   function get price()
   {
      if(this._nPrice == undefined)
      {
         return Math.max(0,Math.round(Number(this._oUnicInfos.p) * (this._nPriceMultiplicator != undefined ? this._nPriceMultiplicator : 0)));
      }
      return this._nPrice;
   }
   function get weight()
   {
      return Number(this._oUnicInfos.w);
   }
   function get isCursed()
   {
      return this._oUnicInfos.m;
   }
   function get normalHit()
   {
      return this._aEffects;
   }
   function get criticalHitBonus()
   {
      return this.getItemFightEffectsText(0);
   }
   function get apCost()
   {
      return this.getItemFightEffectsText(1);
   }
   function get rangeMin()
   {
      return this.getItemFightEffectsText(2);
   }
   function get rangeMax()
   {
      return this.getItemFightEffectsText(3);
   }
   function get criticalHit()
   {
      return this.getItemFightEffectsText(4);
   }
   function get criticalFailure()
   {
      return this.getItemFightEffectsText(5);
   }
   function get lineOnly()
   {
      return this.getItemFightEffectsText(6);
   }
   function get lineOfSight()
   {
      return this.getItemFightEffectsText(7);
   }
   function get effectZones()
   {
      return this._aEffectZones;
   }
   function get characteristics()
   {
      var _loc2_ = new Array();
      _loc2_.push(this.api.lang.getText("ITEM_AP",[this.apCost]));
      _loc2_.push(this.api.lang.getText("ITEM_RANGE",[(this.rangeMin == 0 ? "" : this.rangeMin + " " + this.api.lang.getText("TO_RANGE") + " ") + this.rangeMax]));
      _loc2_.push(this.api.lang.getText("ITEM_CRITICAL_BONUS",[this.criticalHitBonus <= 0 ? String(this.criticalHitBonus) : "+" + this.criticalHitBonus]));
      _loc2_.push((this.criticalHit == 0 ? "" : this.api.lang.getText("ITEM_CRITICAL",[this.criticalHit])) + (!(this.criticalHit != 0 && this.criticalFailure != 0) ? "" : " - ") + (this.criticalFailure == 0 ? "" : this.api.lang.getText("ITEM_MISS",[this.criticalFailure])));
      var _loc3_;
      if(this.criticalHit > 0 && this.ID == this.api.datacenter.Player.weaponItem.ID)
      {
         _loc3_ = this.api.kernel.GameManager.getCriticalHitChance(this.criticalHit);
         _loc2_.push(this.api.lang.getText("ITEM_CRITICAL_REAL",["1/" + _loc3_]));
      }
      return _loc2_;
   }
   function get conditions()
   {
      var _loc2_ = [">","<","=","!"];
      var _loc3_ = this._oUnicInfos.c;
      if(_loc3_ == undefined || _loc3_.length == 0)
      {
         return [String(this.api.lang.getText("NO_CONDITIONS"))];
      }
      var _loc4_ = _loc3_.split("&");
      var _loc5_ = new Array();
      var _loc6_ = 0;
      var _loc7_;
      var _loc8_;
      var _loc11_;
      var _loc10_;
      var _loc9_;
      var _loc12_;
      var _loc13_;
      var _loc14_;
      var _loc15_;
      var _loc16_;
      var _loc17_;
      while(_loc6_ < _loc4_.length)
      {
         _loc4_[_loc6_] = new ank.utils.ExtendedString(_loc4_[_loc6_]).replace(["(",")"],["",""]);
         _loc7_ = _loc4_[_loc6_].split("|");
         _loc8_ = 0;
         for(; _loc8_ < _loc7_.length; _loc8_ = _loc8_ + 1)
         {
            _loc11_ = 0;
            while(_loc11_ < _loc2_.length)
            {
               _loc10_ = _loc2_[_loc11_];
               _loc9_ = _loc7_[_loc8_].split(_loc10_);
               if(_loc9_.length > 1)
               {
                  break;
               }
               _loc11_ = _loc11_ + 1;
            }
            if(_loc9_ != undefined)
            {
               _loc12_ = String(_loc9_[0]);
               _loc13_ = _loc9_[1];
               if(_loc12_ == "PZ")
               {
                  break;
               }
               switch(_loc12_)
               {
                  case "Ps":
                     _loc13_ = this.api.lang.getAlignment(Number(_loc13_)).n;
                     break;
                  case "PS":
                     _loc13_ = _loc13_ != "1" ? this.api.lang.getText("MALE") : this.api.lang.getText("FEMELE");
                     break;
                  case "Pr":
                     _loc13_ = this.api.lang.getAlignmentSpecialization(Number(_loc13_)).n;
                     break;
                  case "Pg":
                     _loc14_ = _loc13_.split(",");
                     if(_loc14_.length == 2)
                     {
                        _loc13_ = this.api.lang.getAlignmentFeat(Number(_loc14_[0])).n + " (" + Number(_loc14_[1]) + ")";
                     }
                     else
                     {
                        _loc13_ = this.api.lang.getAlignmentFeat(Number(_loc13_)).n;
                     }
                     break;
                  case "PG":
                     _loc13_ = this.api.lang.getClassText(Number(_loc13_)).sn;
                     break;
                  case "PJ":
                  case "Pj":
                     _loc15_ = _loc13_.split(",");
                     _loc13_ = this.api.lang.getJobText(_loc15_[0]).n + (_loc15_[1] != undefined ? " (" + this.api.lang.getText("LEVEL_SMALL") + " " + _loc15_[1] + ")" : "");
                     break;
                  case "PO":
                     _loc16_ = new dofus.datacenter.Item(-1,Number(_loc13_),1,0,"",0);
                     _loc13_ = _loc16_.name;
                     break;
                  case "PM":
                     continue;
               }
               _loc12_ = new ank.utils.ExtendedString(_loc12_).replace(["CS","Cs","CV","Cv","CA","Ca","CI","Ci","CW","Cw","CC","Cc","CA","PG","PJ","Pj","PM","PA","PN","PE","<NO>","PS","PR","PL","PK","Pg","Pr","Ps","Pa","PP","PZ","CM"],this.api.lang.getText("ITEM_CHARACTERISTICS").split(","));
               _loc17_ = _loc10_ == "!";
               _loc10_ = new ank.utils.ExtendedString(_loc10_).replace(["!"],[this.api.lang.getText("ITEM_NO")]);
               switch(_loc12_)
               {
                  case "BI":
                     _loc5_.push(this.api.lang.getText("UNUSABLE"));
                     break;
                  case "PO":
                     if(_loc17_)
                     {
                        _loc5_.push(this.api.lang.getText("ITEM_DO_NOT_POSSESS",[_loc13_]) + " <" + _loc10_ + ">");
                     }
                     else
                     {
                        _loc5_.push(this.api.lang.getText("ITEM_DO_POSSESS",[_loc13_]) + " <" + _loc10_ + ">");
                     }
                     break;
                  default:
                     _loc5_.push((_loc8_ <= 0 ? "" : this.api.lang.getText("ITEM_OR") + " ") + _loc12_ + " " + _loc10_ + " " + _loc13_);
               }
            }
         }
         _loc6_ = _loc6_ + 1;
      }
      return _loc5_;
   }
   function get mood()
   {
      return this._nMood;
   }
   function get skin()
   {
      return this._nSkin;
   }
   function set skin(nSkin)
   {
      this._nSkin = nSkin;
   }
   function get params()
   {
      if(!this.isLeavingItem)
      {
         return undefined;
      }
      var _loc3_ = this.skin;
      if(_loc3_ == undefined || _global.isNaN(_loc3_))
      {
         _loc3_ = 0;
      }
      var _loc2_;
      switch(this.mood)
      {
         case 1:
            _loc2_ = "H";
            break;
         case 2:
         case 0:
            _loc2_ = "U";
            break;
         default:
            _loc2_ = "H";
      }
      return {frame:_loc2_ + _loc3_,forceReload:this.isLeavingItem};
   }
   function get skineable()
   {
      return this._bIsSkineable;
   }
   function get isAssociate()
   {
      return this.skineable && this.realType != 113;
   }
   function get realUnicId()
   {
      if(this._nRealUnicId)
      {
         return this._nRealUnicId;
      }
      return this._nUnicID;
   }
   function get maxSkin()
   {
      var _loc2_ = 1;
      while(_loc2_ < LEVEL_STEP.length)
      {
         if(this._nLivingXp < LEVEL_STEP[_loc2_])
         {
            return _loc2_;
         }
         _loc2_ = _loc2_ + 1;
      }
      return LEVEL_STEP.length;
   }
   function get currentLivingXp()
   {
      return this._nLivingXp;
   }
   function get currentLivingLevelXpMax()
   {
      var _loc2_ = 1;
      while(_loc2_ < LEVEL_STEP.length)
      {
         if(this._nLivingXp < LEVEL_STEP[_loc2_])
         {
            return LEVEL_STEP[_loc2_];
         }
         _loc2_ = _loc2_ + 1;
      }
      return -1;
   }
   function get currentLivingLevelXpMin()
   {
      var _loc2_ = 1;
      while(_loc2_ < LEVEL_STEP.length)
      {
         if(this._nLivingXp < LEVEL_STEP[_loc2_])
         {
            return LEVEL_STEP[_loc2_ - 1];
         }
         _loc2_ = _loc2_ + 1;
      }
      return -1;
   }
   function get isSpeakingItem()
   {
      return this.isAssociate || this.realType == 113;
   }
   function get isLeavingItem()
   {
      return this.isAssociate || this.realType == 113;
   }
   function get canBeExchange()
   {
      return this._bCanBeExchange;
   }
   function initialize(nID, nUnicID, nQuantity, nPosition, sEffects, nPrice, nSkin, nMood)
   {
      this.api = _global.API;
      this._itemDateId = DATE_ID--;
      this._nID = nID;
      this._nUnicID = nUnicID;
      this._nQuantity = nQuantity != undefined ? nQuantity : 1;
      this._nPosition = nPosition != undefined ? nPosition : -1;
      if(nPrice != undefined)
      {
         this._nPrice = nPrice;
      }
      this._bCanBeExchange = true;
      this._oUnicInfos = this.api.lang.getItemUnicText(nUnicID);
      this.setEffects(sEffects);
      this._bIsSkineable = false;
      this.updateDataFromEffect();
      var _loc10_ = this.typeText.z;
      var _loc11_ = _loc10_.split("");
      this._aEffectZones = new Array();
      var _loc12_ = 0;
      while(_loc12_ < _loc11_.length)
      {
         this._aEffectZones.push({shape:_loc11_[_loc12_],size:ank.utils.Compressor.decode64(_loc11_[_loc12_ + 1])});
         _loc12_ += 2;
      }
      this._itemLevel = this.level;
      this._itemType = this.type;
      this._itemPrice = this.price;
      this._itemName = this.name;
      this._itemWeight = this.weight;
      this._itemFavorite = !this.isLock ? 1 : 0;
      if(nSkin != undefined)
      {
         this._nSkin = nSkin;
      }
      if(nMood != undefined)
      {
         this._nMood = nMood;
      }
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
   function clone()
   {
      return new dofus.datacenter.Item(this._nID,this._nUnicID,this._nQuantity,this._nPosition,this._sEffects);
   }
   function equals(item)
   {
      return this.unicID == item.unicID;
   }
   function getItemFightEffectsText(nPropertyIndex)
   {
      return this._oUnicInfos.e[nPropertyIndex];
   }
   function updateDataFromEffect()
   {
      var _loc2_;
      for(var k in this._aEffects)
      {
         _loc2_ = this._aEffects[k];
         switch(_loc2_[0])
         {
            case 974:
               this._nLivingXp = !_loc2_[3] ? 0 : _loc2_[3];
               break;
            case 973:
               this._nRealType = !_loc2_[3] ? 0 : _loc2_[3];
               break;
            case 972:
               this._nSkin = !_loc2_[3] ? 0 : _global.parseInt(_loc2_[3]) - 1;
               this._bIsSkineable = true;
               break;
            case 971:
               this._nMood = !_loc2_[3] ? 0 : _loc2_[3];
               break;
            case 970:
               this._sRealGfx = this._oUnicInfos.g;
               this._sGfx = this.api.lang.getItemUnicText(!_loc2_[3] ? 0 : _loc2_[3]).g;
               this._nRealUnicId = _loc2_[3];
               break;
            case 983:
               this._bCanBeExchange = false;
               break;
            case FAVORITE_EFFECT:
               this._bIsLock = true;
         }
      }
   }
   static function getItemDescriptionEffects(aEffects, bVisibleOnly)
   {
      var _loc4_ = new Array();
      var _loc5_ = aEffects.length;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      if(typeof aEffects == "object")
      {
         _loc6_ = 0;
         while(_loc6_ < _loc5_)
         {
            _loc7_ = aEffects[_loc6_];
            _loc8_ = _loc7_[0];
            _loc9_ = new dofus.datacenter.Effect(_loc8_,_loc7_[1],_loc7_[2],_loc7_[3],_loc7_[4]);
            if(_loc9_.description != undefined)
            {
               if(bVisibleOnly == true)
               {
                  if(_loc9_.showInTooltip)
                  {
                     _loc4_.push(_loc9_);
                  }
               }
               else
               {
                  _loc4_.push(_loc9_);
               }
            }
            _loc6_ = _loc6_ + 1;
         }
         return _loc4_;
      }
      return null;
   }
}
