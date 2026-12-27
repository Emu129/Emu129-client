// Fiche d'un objet de l'encyclopédie (EMU129-147). La même classe sert à celle des équipements, avec leur panoplie, et à
// celle des autres objets, avec leur recette. Elle s'ouvre dans un onglet ou dans sa propre fenêtre.
class dofus.graphics.gapi.controls.encyclopedia.ItemSheet extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var addToQueue;
   var _bgh;
   var _btnAction;
   var _btnClose;
   var _btnTabCharacteristics;
   var _btnTabConditions;
   var _btnTabEffects;
   var _ctrIcon;
   var _lblCategory;
   var _lblLevel;
   var _lblName;
   var _lblNoReceipt;
   var _lblReceipt;
   var _lblSetName;
   var _lblWeight;
   var _ldrWarning;
   var _lstInfos;
   var _lstReceipt;
   var _mcBackground;
   var _mcItemSetViewer;
   var _mcTitleBackground;
   var _txtDescription;
   var _oItem;
   // Ligne de la grille d'où vient la fiche
   var _oData;
   var _bShowBaseEffects = false;
   var _sCurrentTab = "Effects";
   static var CLASS_NAME = "EncyclopediaItemSheet";
   static var SUPERTYPE_WEAPON = 2;
   function ItemSheet()
   {
      super();
   }
   // Les effets d'un objet lié dans le chat, ou rien pour un objet du catalogue
   function get hasOwnEffects()
   {
      return this._oItem.compressedEffects != undefined && this._oItem.compressedEffects.length > 0;
   }
   function get isInWindow()
   {
      return this._oData == undefined;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function createChildren()
   {
      if(!this.isInWindow)
      {
         this._oItem = new dofus.datacenter.Item(0,this._oData.id,1);
      }
      this._bgh._visible = !this.isInWindow;
      this._btnClose._visible = !this.isInWindow;
      this._mcTitleBackground._visible = !this.isInWindow;
      this._mcBackground._visible = !this.isInWindow;
      this._mcItemSetViewer._visible = false;
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function initTexts()
   {
      this._btnTabEffects.label = this.api.lang.getText("EFFECTS");
      this._btnTabCharacteristics.label = this.api.lang.getText("CHARACTERISTICS");
      this._btnTabConditions.label = this.api.lang.getText("CONDITIONS");
      this._lblReceipt.text = this.api.lang.getText("ITEM_UTILITY_RECEIPT");
      this._lblNoReceipt.text = this.api.lang.getText("ITEM_UTILITY_NO_RECEIPT");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnAction.addEventListener("click",this);
      this._btnTabEffects.addEventListener("click",this);
      this._btnTabCharacteristics.addEventListener("click",this);
      this._btnTabConditions.addEventListener("click",this);
      this._ctrIcon.addEventListener("click",this);
      this._ctrIcon.addEventListener("over",this);
      this._ctrIcon.addEventListener("out",this);
      this._ldrWarning.addEventListener("over",this);
      this._ldrWarning.addEventListener("out",this);
   }
   function initData()
   {
      var oUnic = this.api.lang.getItemUnicText(this._oItem.unicID);
      this._lblName.styleName = (this._oItem.style != "" ? this._oItem.style : "White") + "LeftMediumBoldLabel";
      this._lblName.text = this._oItem.name;
      this._lblLevel.text = this.api.lang.getText("LEVEL_SMALL") + " " + this._oItem.level;
      this._lblCategory.text = this.api.lang.getItemTypeText(this._oItem.type).n;
      this._lblWeight.text = this._oItem.weight + " " + ank.utils.PatternDecoder.combine(this.api.lang.getText("PODS"),"m",this._oItem.weight < 2);
      this._txtDescription.text = ank.utils.PatternDecoder.getDescription(this.api.lang.fetchString(oUnic.d),this.api.lang.getItemUnicStringText());
      this._ctrIcon.contentData = this._oItem;
      this._ctrIcon.cornerIcon = this.getCornerIcon();
      this._btnTabCharacteristics._visible = this._oItem.superType == SUPERTYPE_WEAPON && !this._oItem.isCeremonial;
      if(this.hasOwnEffects)
      {
         // Un objet lié dans le chat dit ce que son auteur a écrit
         this._ldrWarning.autoLoad = true;
      }
      this.showItemSet();
      this.showRecipe();
      this.setCurrentTab("Effects");
   }
   function getCornerIcon()
   {
      if(this._oItem.needTwoHands)
      {
         return "ItemViewerTwoHand";
      }
      return this._oItem.canTarget ? "ItemViewerTarget" : "";
   }
   function showItemSet()
   {
      var nSetID = this._oItem.itemSetID;
      this._mcItemSetViewer._visible = this._oItem.isFromItemSet;
      if(!this._oItem.isFromItemSet)
      {
         this._lblSetName.text = "";
         return undefined;
      }
      // La panoplie est montrée complète ; un clic sur un objet le retire
      var aItems = this.api.lang.getItemSetText(nSetID).i;
      this._mcItemSetViewer.itemSet = new dofus.datacenter.ItemSet(nSetID,dofus.utils.ItemStatistics.getSetBonus(nSetID,aItems.length),aItems);
      this._lblSetName.text = this.api.lang.getItemSetText(nSetID).n;
   }
   function showRecipe()
   {
      var aRecipe = this.api.lang.getCraftText(this._oItem.unicID);
      this._lstReceipt._visible = aRecipe != undefined;
      this._lblNoReceipt._visible = aRecipe == undefined;
      if(aRecipe == undefined)
      {
         return undefined;
      }
      var aItems = [];
      var i = 0;
      while(i < aRecipe.length)
      {
         aItems.push(new dofus.datacenter.Item(0,aRecipe[i][0],aRecipe[i][1]));
         i = i + 1;
      }
      var eaRecipes = new ank.utils.ExtendedArray();
      eaRecipes.push({craftItem:new dofus.datacenter.Item(0,this._oItem.unicID,1),items:aItems});
      this._lstReceipt.dataProvider = eaRecipes;
   }
   function setCurrentTab(sTab)
   {
      var aTabs = ["Effects","Characteristics","Conditions"];
      this._sCurrentTab = sTab;
      var i = 0;
      while(i < aTabs.length)
      {
         // Le bouton Effets reste actif : un second clic montre les effets du modèle
         this["_btnTab" + aTabs[i]].selected = aTabs[i] != sTab;
         this["_btnTab" + aTabs[i]].enabled = aTabs[i] != sTab || sTab == "Effects";
         i = i + 1;
      }
      this.refreshInfos();
   }
   function refreshInfos()
   {
      var aInfos;
      switch(this._sCurrentTab)
      {
         case "Characteristics":
            aInfos = this._oItem.characteristics;
            break;
         case "Conditions":
            aInfos = this._oItem.conditions;
            break;
         default:
            aInfos = this.hasOwnEffects && !this._bShowBaseEffects ? this._oItem.effects : this._oItem.baseEffects;
      }
      var eaInfos = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < aInfos.length)
      {
         if(aInfos[i] != "")
         {
            eaInfos.push(aInfos[i]);
         }
         i = i + 1;
      }
      this._lstInfos.dataProvider = eaInfos;
   }
   // Objet cliqué dans la recette (CraftViewerCraftItem)
   function craftItem(oItem)
   {
      dofus.graphics.gapi.ui.EncyclopediaDetailsWindow.openForItem(new dofus.datacenter.Item(0,oItem.unicID,1));
   }
   function close()
   {
      this.api.ui.hideTooltip();
      this.removeMovieClip();
   }
   function click(oEvent)
   {
      switch(oEvent.target)
      {
         case this._btnClose:
            this.close();
            break;
         case this._btnAction:
            dofus.graphics.gapi.controls.itemviewer.ItemActionMenu.show(this.api,this._oItem);
            break;
         case this._btnTabEffects:
            if(this._sCurrentTab == "Effects")
            {
               this._bShowBaseEffects = !this._bShowBaseEffects;
            }
            this.setCurrentTab("Effects");
            break;
         case this._btnTabCharacteristics:
            this.setCurrentTab("Characteristics");
            break;
         case this._btnTabConditions:
            this.setCurrentTab("Conditions");
            break;
         case this._ctrIcon:
            if(Key.isDown(dofus.Constants.CHAT_INSERT_ITEM_KEY))
            {
               this.api.kernel.GameManager.insertItemInChat(this._oItem);
            }
         default:
            return;
      }
   }
   function over(oEvent)
   {
      if(oEvent.target == this._ldrWarning)
      {
         this.api.ui.showTooltip(this.api.lang.getText("ITEMS_CHAT_WARNING_ROLLOVER"),this._ldrWarning,-50);
      }
      else if(this._oItem.needTwoHands)
      {
         this.api.ui.showTooltip(this.api.lang.getText("TWO_HANDS_WEAPON"),this._ctrIcon,-20);
      }
      else if(this._oItem.canTarget)
      {
         this.api.ui.showTooltip(this.api.lang.getText("ITEM_TARGETABLE"),this._ctrIcon,-20);
      }
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
