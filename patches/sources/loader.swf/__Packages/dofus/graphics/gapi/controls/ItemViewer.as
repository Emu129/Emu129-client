class dofus.graphics.gapi.controls.ItemViewer extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _bDesc;
   var _bPrice;
   var _btnAction;
   // Description au survol, dans la fiche étroite des hôtels de vente
   var _btnDialog;
   var _btnTabCharacteristics;
   var _btnTabConditions;
   var _btnTabEffects;
   var _lblLevel;
   var _lblName;
   var _lblPrice;
   var _lblWeight;
   var _ldrIcon;
   var _ldrExtraIcon;
   var _ldrTwoHanded;
   var _lstInfos;
   var _mcKamaSymbol;
   var _mcTitle;
   var _oItem;
   var _parent;
   var _pbEthereal;
   var _txtDescription;
   var addToQueue;
   var dispatchEvent;
   var gapi;
   static var CLASS_NAME = "ItemViewer";
   static var EXTRA_ICON_TEXTS = {Favorite:"FAV_LOCK_INFORMATIONS",Ceremonial:"CEREMONIAL_INFORMATIONS",Chaine_Lock:"ITEM_LOCK_INFORMATIONS"};
   var _nDisplayWidth = 316;
   var _bUseButton = false;
   var _bDestroyButton = false;
   var _bTargetButton = false;
   var _sCurrentTab = "Effects";
   var _bShowBaseEffects = false;
   function ItemViewer()
   {
      super();
   }
   function set useButton(bUseButton)
   {
      this._bUseButton = bUseButton;
   }
   function get useButton()
   {
      return this._bUseButton;
   }
   // Montre les effets que le modèle peut avoir plutôt que ceux de l'objet
   function set showBaseEffects(bShowBaseEffects)
   {
      this._bShowBaseEffects = bShowBaseEffects;
   }
   function get showBaseEffects()
   {
      return this._bShowBaseEffects;
   }
   function set destroyButton(bDestroyButton)
   {
      this._bDestroyButton = bDestroyButton;
   }
   function get destroyButton()
   {
      return this._bDestroyButton;
   }
   function set targetButton(bTargetButton)
   {
      this._bTargetButton = bTargetButton;
   }
   function get targetButton()
   {
      return this._bTargetButton;
   }
   function set displayPrice(bDisplayPrice)
   {
      this._bPrice = bDisplayPrice;
      this._lblPrice._visible = bDisplayPrice;
      this._mcKamaSymbol._visible = bDisplayPrice;
   }
   function get displayPrice()
   {
      return this._bPrice;
   }
   function set hideDesc(bDisplayDesc)
   {
      this._bDesc = !bDisplayDesc;
      this._txtDescription._visible = this._bDesc;
      this._txtDescription.scrollBarRight = this._bDesc;
   }
   function get hideDesc()
   {
      return this._bDesc;
   }
   function set itemData(oItem)
   {
      this._oItem = oItem;
      this.addToQueue({object:this,method:this.showItemData,params:[oItem]});
   }
   function get itemData()
   {
      return this._oItem;
   }
   function set displayWidth(nDisplayWidth)
   {
      this._nDisplayWidth = Math.max(316,nDisplayWidth + 2);
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function arrange()
   {
      this._lstInfos._width = this._nDisplayWidth - this._lstInfos._x;
      this._txtDescription._width = this._nDisplayWidth - this._txtDescription._x - 1;
      this._mcTitle._width = this._nDisplayWidth - this._mcTitle._x;
      this._lblLevel._x = this._nDisplayWidth - (316 - this._lblLevel._x);
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this._btnTabCharacteristics._visible = false;
      this._pbEthereal._visible = false;
      this._ldrTwoHanded._visible = false;
      // Pourquoi l'objet est particulier : favori, apparence changée, lié. Place du Retro.
      this.attachMovie("Loader","_ldrExtraIcon",this.getNextHighestDepth(),{_x:73,_y:87.6,scaleContent:true,_visible:false});
      this._ldrExtraIcon.setSize(15,15);
   }
   function initTexts()
   {
      this._btnTabEffects.label = this.api.lang.getText("EFFECTS");
      this._btnTabConditions.label = this.api.lang.getText("CONDITIONS");
      this._btnTabCharacteristics.label = this.api.lang.getText("CHARACTERISTICS");
      this._btnTabEffects.enabled = true;
   }
   function addListeners()
   {
      this._btnAction.addEventListener("click",this);
      this._btnAction.addEventListener("over",this);
      this._btnAction.addEventListener("out",this);
      this._btnDialog.addEventListener("over",this);
      this._btnDialog.addEventListener("out",this);
      this._btnTabEffects.addEventListener("click",this);
      this._btnTabCharacteristics.addEventListener("click",this);
      this._btnTabConditions.addEventListener("click",this);
      this._pbEthereal.addEventListener("over",this);
      this._pbEthereal.addEventListener("out",this);
      this._ldrExtraIcon.onRollOver = function()
      {
         this._parent.over({target:this});
      };
      this._ldrExtraIcon.onRollOut = function()
      {
         this._parent.out({target:this});
      };
      this._ldrTwoHanded.onRollOver = function()
      {
         this._parent.over({target:this});
      };
      this._ldrTwoHanded.onRollOut = function()
      {
         this._parent.out({target:this});
      };
   }
   function showItemData(oItem)
   {
      var _loc3_;
      if(oItem != undefined)
      {
         this._lblName.text = oItem.name;
         if(dofus.Constants.DEBUG)
         {
            this._lblName.text += " (" + oItem.unicID + ")";
         }
         if(oItem.style == "")
         {
            this._lblName.styleName = "WhiteLeftMediumBoldLabel";
         }
         else
         {
            this._lblName.styleName = oItem.style + "LeftMediumBoldLabel";
         }
         this._lblLevel.text = this.api.lang.getText("LEVEL_SMALL") + oItem.level;
         this._txtDescription.text = oItem.description;
         this._ldrIcon.contentParams = oItem.params;
         this._ldrIcon.contentPath = oItem.iconFile;
         this.updateCurrentTabInformations();
         if(oItem.superType == 2 && !oItem.isCeremonial)
         {
            this._btnTabCharacteristics._visible = true;
         }
         else
         {
            if(this._sCurrentTab == "Characteristics")
            {
               this.setCurrentTab("Effects");
            }
            this._btnTabCharacteristics._visible = false;
         }
         dofus.graphics.gapi.controls.inventory.MoneySymbol.show(this,this._mcKamaSymbol,oItem.tokenID,this._bPrice);
         this._lblPrice.text = oItem.price != undefined ? new ank.utils.ExtendedString(oItem.price).addMiddleChar(this.api.lang.getConfigText("THOUSAND_SEPARATOR"),3) : "";
         this._lblWeight.text = oItem.weight + " " + ank.utils.PatternDecoder.combine(this._parent.api.lang.getText("PODS"),"m",oItem.weight < 2);
         if(oItem.isEthereal)
         {
            _loc3_ = oItem.etherealResistance;
            this._pbEthereal.maximum = _loc3_.param3;
            this._pbEthereal.value = _loc3_.param2;
            this._pbEthereal._visible = true;
            if(_loc3_.param2 < 4)
            {
               this._pbEthereal.styleName = "EtherealCriticalProgressBar";
            }
            else
            {
               this._pbEthereal.styleName = "EtherealNormalProgressBar";
            }
         }
         else
         {
            this._pbEthereal._visible = false;
         }
         this._ldrTwoHanded._visible = oItem.needTwoHands;
         this._ldrExtraIcon.contentPath = oItem.cornerIconFile;
         this._ldrExtraIcon._visible = oItem.cornerIconFile != "";
      }
      else if(this._lblName.text != undefined)
      {
         this._lblName.text = "";
         this._lblLevel.text = "";
         this._txtDescription.text = "";
         this._ldrIcon.contentPath = "";
         this._lstInfos.removeAll();
         this._lblPrice.text = "";
         this._lblWeight.text = "";
         this._pbEthereal._visible = false;
         this._ldrTwoHanded._visible = false;
         this._ldrExtraIcon._visible = false;
      }
   }
   function updateCurrentTabInformations()
   {
      var _loc2_ = new ank.utils.ExtendedArray();
      switch(this._sCurrentTab)
      {
         case "Effects":
            var aEffects = !this._bShowBaseEffects ? this._oItem.effects : this._oItem.baseEffects;
            for(var s in aEffects)
            {
               if(aEffects[s].description.length > 0)
               {
                  _loc2_.push(aEffects[s]);
               }
            }
            break;
         case "Characteristics":
            for(var s in this._oItem.characteristics)
            {
               if(this._oItem.characteristics[s].length > 0)
               {
                  _loc2_.push(this._oItem.characteristics[s]);
               }
            }
            break;
         case "Conditions":
            for(var s in this._oItem.conditions)
            {
               if(this._oItem.conditions[s].length > 0)
               {
                  _loc2_.push(this._oItem.conditions[s]);
               }
            }
      }
      _loc2_.reverse();
      this._lstInfos.dataProvider = _loc2_;
   }
   function setCurrentTab(sNewTab)
   {
      var _loc3_ = this["_btnTab" + this._sCurrentTab];
      var _loc4_ = this["_btnTab" + sNewTab];
      _loc3_.selected = true;
      _loc3_.enabled = true;
      _loc4_.selected = false;
      // L'onglet « Effets » reste cliquable : il passe des effets de l'objet à ceux que son modèle peut avoir
      _loc4_.enabled = sNewTab == "Effects";
      this._sCurrentTab = sNewTab;
      this.updateCurrentTabInformations();
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnTabEffects":
            if(this._sCurrentTab == "Effects")
            {
               this._bShowBaseEffects = !this._bShowBaseEffects;
            }
            this.setCurrentTab("Effects");
            break;
         case "_btnTabCharacteristics":
            this.setCurrentTab("Characteristics");
            break;
         case "_btnTabConditions":
            this.setCurrentTab("Conditions");
            break;
         case "_btnAction":
            dofus.graphics.gapi.controls.itemviewer.ItemActionMenu.show(this.api,this._oItem,this);
         default:
            return;
      }
   }
   function over(oEvent)
   {
      var _loc3_;
      switch(oEvent.target._name)
      {
         case "_pbEthereal":
            _loc3_ = this._oItem.etherealResistance;
            this.gapi.showTooltip(_loc3_.description,oEvent.target,-20);
            break;
         case "_btnDialog":
            this.gapi.showTooltip(this._oItem.description,oEvent.target,-20);
            break;
         case "_ldrExtraIcon":
            this.gapi.showTooltip(this.api.lang.getText(EXTRA_ICON_TEXTS[this._oItem.cornerIconFile]),oEvent.target,-20);
            break;
         case "_ldrTwoHanded":
            this.gapi.showTooltip(this.api.lang.getText("TWO_HANDS_WEAPON"),this._ldrTwoHanded,-20);
         default:
            return;
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
