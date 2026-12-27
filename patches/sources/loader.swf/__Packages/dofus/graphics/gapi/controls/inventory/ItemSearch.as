// Recherche d'un objet par son nom, comme dans Dofus Retro (EMU129-135) : la loupe remplace la liste des types par un
// champ de texte. Le propriétaire est prévenu par refreshSearch() et demande pour chaque objet s'il est à montrer.
class dofus.graphics.gapi.controls.inventory.ItemSearch
{
   var _btnSearch;
   var _cbTypes;
   var _lblPlaceholder;
   var _mcBackground;
   var _mcOwner;
   var _nWidth;
   var _oApi;
   var _sQuery;
   var _tiSearch;
   static var MIN_CHARACTERS = 2;
   static var ALLOWED_CHARACTERS = " \\-a-zA-Z0-9\'()àâäçéèêëîïôöùûüÀÂÄÇÉÈÊËÎÏÔÖÙÛÜ";
   static var FIELD_HEIGHT = 20;
   static var BUTTON_SIZE = 20;
   static var BUTTON_GAP = 4;
   // cbTypes : la liste des types, dont le champ prend la place
   function ItemSearch(mcOwner, oApi, cbTypes, nX, nY, nWidth)
   {
      this._mcOwner = mcOwner;
      this._oApi = oApi;
      this._cbTypes = cbTypes;
      this._sQuery = "";
      cbTypes._x = nX;
      cbTypes._y = nY;
      this._nWidth = nWidth;
      this._mcBackground = mcOwner.createEmptyMovieClip("_mcSearchBackground",mcOwner.getNextHighestDepth());
      this._mcBackground._x = nX;
      this._mcBackground._y = nY;
      mcOwner.drawRoundRect(this._mcBackground,0,0,nWidth,FIELD_HEIGHT,5,16777215,100);
      // Le fond arrête la souris : sans lui, le clic traverserait jusqu'à la liste des types
      this._mcBackground.onRelease = function()
      {
      };
      this._mcBackground.useHandCursor = false;
      mcOwner.attachMovie("Label","_lblSearchPlaceholder",mcOwner.getNextHighestDepth(),{_x:nX,_y:nY + 2,styleName:"GreyLeftSmallLabel"});
      this._lblPlaceholder = mcOwner._lblSearchPlaceholder;
      this._lblPlaceholder.setSize(nWidth,FIELD_HEIGHT - 2);
      mcOwner.attachMovie("TextInput","_tiSearch",mcOwner.getNextHighestDepth(),{_x:nX,_y:nY + 1,styleName:"BrownLeftSmallLabel",restrict:ALLOWED_CHARACTERS,maxChars:40});
      this._tiSearch = mcOwner._tiSearch;
      this._tiSearch.setSize(nWidth,FIELD_HEIGHT - 1);
      this._btnSearch = dofus.graphics.gapi.controls.inventory.FilterButton.create(mcOwner,"_btnSearch",nX + nWidth + BUTTON_GAP,nY,"Loupe",BUTTON_SIZE);
      this.setOpen(false);
   }
   function get button()
   {
      return this._btnSearch;
   }
   function get isOpen()
   {
      return this._tiSearch._visible == true;
   }
   // La recherche filtre-t-elle les objets ? Il lui faut assez de lettres.
   function get isActive()
   {
      return this._sQuery.length >= MIN_CHARACTERS;
   }
   // À appeler quand la fenêtre ajoute ses écouteurs
   function addListeners()
   {
      // Pas plus tôt : la liste reprend sa taille d'origine quand elle s'initialise
      this._cbTypes.setSize(this._nWidth,FIELD_HEIGHT);
      this._lblPlaceholder.text = this._oApi.lang.getText("NAME_MINIMUM_CHARACTERS",[MIN_CHARACTERS]);
      this._btnSearch.addEventListener("click",this);
      this._btnSearch.addEventListener("over",this);
      this._btnSearch.addEventListener("out",this);
      this._tiSearch.addEventListener("change",this);
   }
   function accepts(oItem)
   {
      return !this.isActive || oItem.searchText.indexOf(this._sQuery) != -1;
   }
   function close()
   {
      if(this.isOpen)
      {
         this._btnSearch.selected = false;
         this.setOpen(false);
      }
   }
   // Montre ou cache tout le bloc, avec la liste des types
   function setVisible(bVisible)
   {
      this.close();
      this._btnSearch._visible = bVisible;
      this._cbTypes._visible = bVisible;
   }
   function setOpen(bOpen)
   {
      this._sQuery = "";
      this._mcBackground._visible = bOpen;
      this._tiSearch._visible = bOpen;
      this._lblPlaceholder._visible = bOpen;
      this._cbTypes._visible = !bOpen;
      if(bOpen)
      {
         this._cbTypes.removeList();
         this._tiSearch.text = "";
         this._tiSearch.setFocus();
      }
      else if(this._tiSearch.focused)
      {
         Selection.setFocus(null);
      }
   }
   function click(oEvent)
   {
      this.setOpen(this._btnSearch.selected);
      this._mcOwner.refreshSearch();
   }
   function change(oEvent)
   {
      var sText = this._tiSearch.text;
      this._lblPlaceholder._visible = this.isOpen && sText.length == 0;
      var sQuery = dofus.utils.TextSearch.normalize(sText);
      if(sQuery == this._sQuery)
      {
         return undefined;
      }
      var bWasActive = this.isActive;
      this._sQuery = sQuery;
      if(bWasActive || this.isActive)
      {
         this._mcOwner.refreshSearch();
      }
   }
   function over(oEvent)
   {
      this._oApi.ui.showTooltip(this._oApi.lang.getText("SEARCH"),oEvent.target,-20);
   }
   function out(oEvent)
   {
      this._oApi.ui.hideTooltip();
   }
}
