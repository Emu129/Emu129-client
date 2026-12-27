// Étable et enclos, comme dans Dofus Retro (EMU129-145) : une liste par lieu (étable, enclos, sac), avec un filtre ou une
// recherche, la monture équipée, et la fiche de la monture choisie avec ses actions.
class dofus.graphics.gapi.ui.MountStorage extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aLists;
   var _aMounts;
   var _aTitles;
   var _btnAction;
   var _btnClose;
   var _btnEquip;
   var _btnGiveBack;
   var _btnInventory;
   var _btnInventoryInfos;
   var _btnMountPark;
   var _btnShed;
   var _dgInventory;
   var _dgMountPark;
   var _dgShed;
   var _lblEquipMountLevel;
   var _lblEquipMountModel;
   var _lblEquipMountName;
   var _lblEquipNoMount;
   var _lblTitle;
   var _ldrSprite;
   var _mcArrowEquip;
   var _mcArrowGiveBack;
   var _mcArrowInventory;
   var _mcArrowMountPark;
   var _mcArrowShed;
   var _mcRectanglePreview;
   var _mvMountViewer;
   var _nActionFrom;
   var _nOverFrom;
   var _nSelectFrom;
   var _oActionMount;
   var _sCurrentTab;
   var _winEquip;
   var _winInventory;
   var _winMountPark;
   var _winMountViewer;
   var _winShed;
   static var CLASS_NAME = "MountStorage";
   // Lieux, tels que le serveur les numérote
   static var INVENTORY = 0;
   static var SHED = 1;
   static var MOUNTPARK = 2;
   static var EQUIP = 3;
   static var LIST_COUNT = 3;
   static var MIN_FECONDABLE_LEVEL = 5;
   static var NAME_MAX_CHARACTERS = 16;
   // Texte de chaque filtre, dans l'ordre de la liste ; acceptsFilter() dit quelles montures il garde
   static var FILTERS = ["WITHOUT_TYPE_FILTER","MOUNT_FILTER_FECONDABLE","MOUNT_FILTER_NOT_FECONDABLE","MOUNT_FILTER_SERENITY_POSITIVE","MOUNT_FILTER_SERENITY_NEGATIVE","MOUNT_FILTER_SERENITY_MEDIUM","MOUNT_FILTER_NEED_LOVE","MOUNT_FILTER_NEED_STAMINA","MOUNT_FILTER_NEED_ENERGY","MOUNT_FILTER_NEED_MATURITY","MOUNT_FILTER_LOVE_OK","MOUNT_FILTER_STAMINA_OK","MOUNT_FILTER_ENERGY_MAX","MOUNT_FILTER_FECONDEE","MOUNT_FILTER_NONAME","MOUNT_FILTER_MUSTXP","MOUNT_FILTER_NOTIRED","MOUNT_FILTER_TIRED","MOUNT_FILTER_STERILE","MOUNT_FILTER_MOUNTABLE","MOUNT_FILTER_CAPACITY"];
   function MountStorage()
   {
      super();
   }
   function set mounts(eaMounts)
   {
      this.setMounts(SHED,eaMounts);
   }
   function set parkMounts(eaMounts)
   {
      this.setMounts(MOUNTPARK,eaMounts);
   }
   function set inventoryMounts(eaMounts)
   {
      this.setMounts(INVENTORY,eaMounts);
   }
   function set currentTab(sTab)
   {
      this._sCurrentTab = sTab;
   }
   function setMounts(nPlace, eaMounts)
   {
      if(this._aMounts == undefined)
      {
         this._aMounts = new Array();
      }
      this._aMounts[nPlace] = eaMounts;
      this.refreshList(nPlace);
   }
   function getMounts(nPlace)
   {
      return this._aMounts[nPlace];
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function callClose()
   {
      this.api.network.Exchange.leave();
      return true;
   }
   function destroy()
   {
      this.api.ui.hideTooltip();
      this.api.ui.unloadUIComponent("PopupText");
      this.api.ui.unloadUIComponent("ChooseFeed");
   }
   function createChildren()
   {
      this.hideMount();
      this.createLists();
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.initData});
      this.api.ui.unloadLastUIAutoHideComponent();
   }
   function createLists()
   {
      this._aLists = new Array();
      this._aLists[INVENTORY] = this.createList("Inventory",this._dgInventory,this._winInventory,"INVENTORY_SHORTCUT");
      this._aLists[SHED] = this.createList("Shed",this._dgShed,this._winShed,"MOUNT_SHED");
      this._aLists[MOUNTPARK] = this.createList("Park",this._dgMountPark,this._winMountPark,"MOUNT_PARK");
   }
   function createList(sSuffix, dgList, winList, sTitleKey)
   {
      var oList = {};
      oList.grid = dgList;
      oList.window = winList;
      oList.titleKey = sTitleKey;
      oList.combo = this["_cbFilter" + sSuffix];
      oList.button = this["_btnSearch" + sSuffix];
      oList.background = this["_srSearch" + sSuffix];
      oList.search = new dofus.graphics.gapi.controls.SearchField(this,this.api,this["_tiSearch" + sSuffix]);
      return oList;
   }
   function addListeners()
   {
      this.api.datacenter.Player.addEventListener("mountChanged",this);
      var aButtons = [this._btnClose,this._btnShed,this._btnMountPark,this._btnInventory,this._btnEquip,this._btnGiveBack,this._btnAction];
      var i = 0;
      while(i < aButtons.length)
      {
         aButtons[i].addEventListener("click",this);
         i = i + 1;
      }
      this._btnAction.addEventListener("over",this);
      this._btnAction.addEventListener("out",this);
      this._btnInventoryInfos.addEventListener("over",this);
      this._btnInventoryInfos.addEventListener("out",this);
      i = 0;
      while(i < LIST_COUNT)
      {
         var oList = this._aLists[i];
         oList.combo.addEventListener("itemSelected",this);
         oList.grid.addEventListener("itemSelected",this);
         oList.grid.addEventListener("itemRollOver",this);
         oList.button.addEventListener("click",this);
         i = i + 1;
      }
      var ref = this;
      this._mcRectanglePreview.onRelease = function()
      {
         ref.selectMount(ref.api.datacenter.Player.mount,EQUIP);
      };
   }
   function initTexts()
   {
      this._lblTitle.text = this.api.lang.getText("MOUNT_MANAGER");
      this._winEquip.title = this.api.lang.getText("MOUNT_INVENTORY");
      this._lblEquipNoMount.text = this.api.lang.getText("MOUNT_NO_EQUIP");
      this._btnShed.label = this.api.lang.getText("MOUNT_SHED_ACTION");
      this._btnMountPark.label = this.api.lang.getText("MOUNT_PARK_ACTION");
      this._btnInventory.label = this.api.lang.getText("MOUNT_CERTIFICATE_ACTION");
      this._btnEquip.label = this.api.lang.getText("MOUNT_INVENTORY_ACTION");
      var i = 0;
      while(i < LIST_COUNT)
      {
         var oList = this._aLists[i];
         oList.grid.columnsNames = ["T.","S.",this.api.lang.getText("NAME_BIG"),this.api.lang.getText("LEVEL_SMALL"),""];
         oList.search.addListeners();
         this.fillFilters(oList.combo);
         this.showSearch(i,false);
         i = i + 1;
      }
   }
   function initData()
   {
      this._mvMountViewer.currentTab = this._sCurrentTab;
      var i = 0;
      while(i < LIST_COUNT)
      {
         this.refreshList(i);
         i = i + 1;
      }
      this.refreshTitles();
      this.mountChanged();
   }
   function fillFilters(cbFilter)
   {
      var eaFilters = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < FILTERS.length)
      {
         eaFilters.push({label:this.api.lang.getText(FILTERS[i]),id:FILTERS[i]});
         i = i + 1;
      }
      cbFilter.dataProvider = eaFilters;
      cbFilter.selectedIndex = 0;
   }
   function acceptsFilter(oMount, sFilter)
   {
      var nReady = dofus.datacenter.Mount.READY_THRESHOLD;
      var nNeutral = dofus.datacenter.Mount.SERENITY_NEUTRAL_RANGE;
      switch(sFilter)
      {
         case "MOUNT_FILTER_FECONDABLE":
            return oMount.mature && oMount.love >= nReady && oMount.stamina >= nReady && (oMount.wild || oMount.level >= MIN_FECONDABLE_LEVEL);
         case "MOUNT_FILTER_NOT_FECONDABLE":
            return oMount.level >= MIN_FECONDABLE_LEVEL && oMount.reprod != oMount.reprodMax && oMount.reprod != -1 && !oMount.fecondable;
         case "MOUNT_FILTER_SERENITY_POSITIVE":
            return oMount.serenity >= 0;
         case "MOUNT_FILTER_SERENITY_NEGATIVE":
            return oMount.serenity < 0;
         case "MOUNT_FILTER_SERENITY_MEDIUM":
            return Math.abs(oMount.serenity) <= nNeutral;
         case "MOUNT_FILTER_NEED_LOVE":
            return oMount.love < nReady;
         case "MOUNT_FILTER_LOVE_OK":
            return oMount.love >= nReady;
         case "MOUNT_FILTER_NEED_STAMINA":
            return oMount.stamina < nReady;
         case "MOUNT_FILTER_STAMINA_OK":
            return oMount.stamina >= nReady;
         case "MOUNT_FILTER_NEED_ENERGY":
            return oMount.energy < oMount.energyMax;
         case "MOUNT_FILTER_ENERGY_MAX":
            return oMount.energy == oMount.energyMax;
         case "MOUNT_FILTER_NEED_MATURITY":
            return oMount.maturity < oMount.maturityMax;
         case "MOUNT_FILTER_FECONDEE":
            return oMount.fecondation > 0;
         case "MOUNT_FILTER_NONAME":
            return oMount.name == this.api.lang.getText("NO_NAME");
         case "MOUNT_FILTER_MUSTXP":
            return oMount.mature && oMount.level < MIN_FECONDABLE_LEVEL;
         case "MOUNT_FILTER_NOTIRED":
            return oMount.tired < oMount.tiredMax;
         case "MOUNT_FILTER_TIRED":
            return oMount.tired == oMount.tiredMax;
         case "MOUNT_FILTER_STERILE":
            return oMount.reprod >= oMount.reprodMax;
         case "MOUNT_FILTER_MOUNTABLE":
            return oMount.mountable;
         case "MOUNT_FILTER_CAPACITY":
            return oMount.capacities.length > 0;
         default:
            return true;
      }
   }
   // Le champ de recherche prend la place du filtre
   function showSearch(nPlace, bShow)
   {
      var oList = this._aLists[nPlace];
      oList.button.selected = bShow;
      oList.background._visible = bShow;
      oList.combo._visible = !bShow;
      oList.search.show(bShow);
   }
   function refreshSearch()
   {
      this.hideMount();
      var i = 0;
      while(i < LIST_COUNT)
      {
         this.refreshList(i);
         i = i + 1;
      }
   }
   function refreshList(nPlace)
   {
      var oList = this._aLists[nPlace];
      if(!this.initialized || oList == undefined)
      {
         return undefined;
      }
      var eaMounts = this._aMounts[nPlace];
      var sFilter = oList.combo.selectedItem.id;
      var eaShown = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < eaMounts.length)
      {
         var oMount = eaMounts[i];
         if(this.acceptsFilter(oMount,sFilter) && oList.search.accepts(oMount.name + " " + oMount.modelName))
         {
            eaShown.push(oMount);
         }
         i = i + 1;
      }
      oList.grid.dataProviderKeepSort = eaShown;
   }
   // Une monture est arrivée dans un lieu ou l'a quitté
   function modelChanged(oEvent)
   {
      var i = 0;
      while(i < LIST_COUNT)
      {
         if(this._aMounts[i] == oEvent.target)
         {
            this.refreshList(i);
         }
         i = i + 1;
      }
      this.hideMount();
   }
   function setStorageCounts(aShed, aPark, aCertificates)
   {
      this._aTitles = new Array();
      this._aTitles[SHED] = {count:Number(aShed[0]),max:Number(aShed[1])};
      this._aTitles[MOUNTPARK] = {count:Number(aPark[0]),max:Number(aPark[1])};
      this._aTitles[INVENTORY] = {bag:Number(aCertificates[0]),bank:Number(aCertificates[1]),store:Number(aCertificates[2]),max:Number(aCertificates[3])};
      this._aTitles[INVENTORY].count = this._aTitles[INVENTORY].bag + this._aTitles[INVENTORY].bank + this._aTitles[INVENTORY].store;
      this.refreshTitles();
   }
   function refreshTitles()
   {
      var i = 0;
      while(i < LIST_COUNT)
      {
         var oList = this._aLists[i];
         var sTitle = this.api.lang.getText(oList.titleKey);
         if(this._aTitles != undefined)
         {
            // Un maximum à 0 veut dire sans limite
            sTitle += " (" + this._aTitles[i].count + (this._aTitles[i].max > 0 ? "/" + this._aTitles[i].max : "") + ")";
         }
         oList.window.title = sTitle;
         i = i + 1;
      }
   }
   function mountChanged(oEvent)
   {
      this.hideMount();
      var oMount = this.api.datacenter.Player.mount;
      var bEquipped = oMount != undefined;
      if(bEquipped)
      {
         oMount.addEventListener("nameChanged",this);
         this._lblEquipMountModel.text = oMount.modelName;
         this._lblEquipMountName.text = oMount.name;
         this._lblEquipMountLevel.text = this.api.lang.getText("LEVEL") + " : " + oMount.level;
         this._ldrSprite.colors = [oMount.color1,oMount.color2,oMount.color3];
         this._ldrSprite.gfxID = oMount.gfxID;
      }
      this._lblEquipNoMount._visible = !bEquipped;
      this._lblEquipMountModel._visible = bEquipped;
      this._lblEquipMountName._visible = bEquipped;
      this._lblEquipMountLevel._visible = bEquipped;
      this._ldrSprite._visible = bEquipped;
      this._mcRectanglePreview._visible = bEquipped;
   }
   function nameChanged(oEvent)
   {
      this._lblEquipMountName.text = this.api.datacenter.Player.mount.name;
   }
   function hideMount()
   {
      this.selectMount(undefined);
   }
   // Montre une monture et les boutons qui l'envoient ailleurs
   function selectMount(oMount, nPlace)
   {
      this._nSelectFrom = nPlace;
      var bShown = oMount != undefined;
      if(bShown)
      {
         this._mvMountViewer.mount = oMount;
      }
      this._winMountViewer._visible = bShown;
      this._mvMountViewer._visible = bShown;
      this._btnAction._visible = bShown;
      var bMovable = bShown && this.isMovable(oMount,nPlace);
      this.showButton(this._btnShed,this._mcArrowShed,bMovable && nPlace != SHED);
      this.showButton(this._btnMountPark,this._mcArrowMountPark,bMovable && nPlace != MOUNTPARK);
      this.showButton(this._btnInventory,this._mcArrowInventory,bMovable && nPlace != INVENTORY);
      this.showButton(this._btnEquip,this._mcArrowEquip,bMovable && nPlace != EQUIP);
      var bGiveBack = bShown && this.canGiveBack(oMount,nPlace);
      if(bGiveBack)
      {
         this._btnGiveBack.label = this.api.lang.getText("MOUNT_GIVE_BACK_ACTION") + " " + oMount.ownerName;
      }
      this.showButton(this._btnGiveBack,this._mcArrowGiveBack,bGiveBack);
   }
   function showButton(btnMove, mcArrow, bShow)
   {
      btnMove._visible = bShow;
      mcArrow._visible = bShow;
   }
   // Dans l'enclos, on ne déplace que ses montures
   function isMovable(oMount, nPlace)
   {
      return nPlace != MOUNTPARK || oMount.isMine;
   }
   function canGiveBack(oMount, nPlace)
   {
      return !this.isMovable(oMount,nPlace) && this.api.datacenter.Player.guildInfos.playerRights.canGiveBackMemberMount == true;
   }
   function moveMount(oMount, nPlace, nTarget)
   {
      this.api.network.Exchange.moveMount(nPlace,nTarget,oMount.ID);
   }
   function ask(sName, sText, oMount, nPlace)
   {
      this._oActionMount = oMount;
      this._nActionFrom = nPlace;
      this.api.kernel.showMessage(undefined,sText,"CAUTION_YESNO",{name:sName,listener:this});
   }
   function giveBackMount(oMount, nPlace)
   {
      this.ask("GiveBackMount",this.api.lang.getText("DO_U_GIVE_BACK_THIS_MOUNT",[oMount.name,oMount.ownerName]),oMount,nPlace);
   }
   function castrateMount(oMount, nPlace)
   {
      this.ask("CastrateMount",this.api.lang.getText("DO_U_CASTRATE_YOUR_MOUNT"),oMount,nPlace);
   }
   function freeMount(oMount, nPlace)
   {
      this.ask("FreeMount",this.api.lang.getText("DO_U_KILL_YOUR_MOUNT"),oMount,nPlace);
   }
   function yes(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "AskYesNoGiveBackMount":
            this.moveMount(this._oActionMount,this._nActionFrom,SHED);
            break;
         case "AskYesNoCastrateMount":
            this.api.network.Exchange.castrateMount(this._nActionFrom,this._oActionMount.ID);
            break;
         case "AskYesNoFreeMount":
            this.api.network.Exchange.freeMount(this._nActionFrom,this._oActionMount.ID);
      }
   }
   function renameMount(oMount, nPlace)
   {
      var mcPopup = this.api.ui.loadUIComponent("PopupText","PopupText",{value:oMount.name,restrict:"a-zA-Z",maxChars:NAME_MAX_CHARACTERS,params:{mount:oMount,place:nPlace}});
      mcPopup.addEventListener("validate",this);
   }
   function validate(oEvent)
   {
      if(oEvent.value.length > 0)
      {
         this.api.network.Exchange.renameMount(oEvent.params.place,oEvent.params.mount.ID,oEvent.value);
      }
   }
   function feedMount(oMount, nPlace)
   {
      this.api.ui.loadUIComponent("ChooseFeed","ChooseFeed",{itemsType:["isFoodForMount"],item:oMount,mountPlace:nPlace});
   }
   function createMountPopupMenu(oMount, nPlace)
   {
      if(nPlace == undefined)
      {
         nPlace = this._nOverFrom;
      }
      var bMovable = this.isMovable(oMount,nPlace);
      var pmMenu = this.api.ui.createPopupMenu();
      pmMenu.addStaticItem(this.api.lang.getText("MOUNT_MOVE_TO",[oMount.name]));
      pmMenu.addItem(this.api.lang.getText("MOUNT_SHED"),this,this.moveMount,[oMount,nPlace,SHED],bMovable && nPlace != SHED);
      pmMenu.addItem(this.api.lang.getText("MOUNT_PARK"),this,this.moveMount,[oMount,nPlace,MOUNTPARK],bMovable && nPlace != MOUNTPARK);
      pmMenu.addItem(this.api.lang.getText("INVENTORY_SHORTCUT"),this,this.moveMount,[oMount,nPlace,INVENTORY],bMovable && nPlace != INVENTORY);
      pmMenu.addItem(this.api.lang.getText("MOUNT_INVENTORY"),this,this.moveMount,[oMount,nPlace,EQUIP],bMovable && nPlace != EQUIP);
      if(!bMovable)
      {
         pmMenu.addItem(this.api.lang.getText("MOUNT_GIVE_BACK_ACTION") + " " + oMount.ownerName,this,this.giveBackMount,[oMount,nPlace],this.canGiveBack(oMount,nPlace));
      }
      pmMenu.addStaticItem(this.api.lang.getText("MOUNT_ACTION_TOOLTIP"));
      pmMenu.addItem(this.api.lang.getText("MOUNT_FEED_TOOLTIP"),this,this.feedMount,[oMount,nPlace],bMovable && oMount.energy < oMount.energyMax);
      pmMenu.addItem(this.api.lang.getText("MOUNT_RENAME_TOOLTIP"),this,this.renameMount,[oMount,nPlace],bMovable);
      pmMenu.addItem(this.api.lang.getText("MOUNT_CASTRATE_TOOLTIP"),this,this.castrateMount,[oMount,nPlace],bMovable && oMount.reprod != -1);
      pmMenu.addItem(this.api.lang.getText("MOUNT_KILL_TOOLTIP"),this,this.freeMount,[oMount,nPlace],bMovable);
      pmMenu.show(_root._xmouse,_root._ymouse);
   }
   function click(oEvent)
   {
      var oMount = this._mvMountViewer.mount;
      switch(oEvent.target)
      {
         case this._btnClose:
            this.callClose();
            return undefined;
         case this._btnShed:
            this.moveMount(oMount,this._nSelectFrom,SHED);
            return undefined;
         case this._btnMountPark:
            this.moveMount(oMount,this._nSelectFrom,MOUNTPARK);
            return undefined;
         case this._btnInventory:
            this.moveMount(oMount,this._nSelectFrom,INVENTORY);
            return undefined;
         case this._btnEquip:
            this.moveMount(oMount,this._nSelectFrom,EQUIP);
            return undefined;
         case this._btnGiveBack:
            this.giveBackMount(oMount,this._nSelectFrom);
            return undefined;
         case this._btnAction:
            this.createMountPopupMenu(oMount,this._nSelectFrom);
            return undefined;
      }
      var i = 0;
      while(i < LIST_COUNT)
      {
         if(oEvent.target == this._aLists[i].button)
         {
            this.showSearch(i,oEvent.target.selected);
         }
         i = i + 1;
      }
   }
   function itemSelected(oEvent)
   {
      var i = 0;
      while(i < LIST_COUNT)
      {
         if(oEvent.target == this._aLists[i].grid)
         {
            this.selectMount(oEvent.row.item,i);
         }
         else if(oEvent.target == this._aLists[i].combo)
         {
            this.hideMount();
            this.refreshList(i);
         }
         i = i + 1;
      }
   }
   // Le clic droit a besoin de savoir de quelle liste vient la monture survolée
   function itemRollOver(oEvent)
   {
      var i = 0;
      while(i < LIST_COUNT)
      {
         if(oEvent.owner == this._aLists[i].grid)
         {
            this._nOverFrom = i;
         }
         i = i + 1;
      }
   }
   function over(oEvent)
   {
      var sText = this.api.lang.getText("MOUNT_ACTION_TOOLTIP");
      if(oEvent.target == this._btnInventoryInfos)
      {
         var oCount = this._aTitles[INVENTORY];
         sText = this.api.lang.getText("INVENTORY_SHORTCUT") + " : " + oCount.bag;
         sText += "\n" + this.api.lang.getText("BANK") + " : " + oCount.bank;
         sText += "\n" + this.api.lang.getText("BIGSTORE") + " : " + oCount.store;
      }
      this.api.ui.showTooltip(sText,oEvent.target,-20);
   }
   function out(oEvent)
   {
      this.api.ui.hideTooltip();
   }
}
