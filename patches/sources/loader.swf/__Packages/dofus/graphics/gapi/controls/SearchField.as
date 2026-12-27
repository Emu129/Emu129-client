// Champ de recherche d'une liste, comme dans Dofus Retro (EMU129-141) : il ajoute au champ de texte d'une fenêtre son
// texte d'attente, et prévient la fenêtre par refreshSearch() quand la recherche change.
class dofus.graphics.gapi.controls.SearchField
{
   var _lblPlaceholder;
   var _mcOwner;
   var _oApi;
   var _nMinimum;
   var _sPlaceholder;
   var _sQuery;
   var _tiSearch;
   static var MIN_CHARACTERS = 2;
   static var PLACEHOLDER_WIDTH = 130;
   static var PLACEHOLDER_HEIGHT = 16;
   // nMinimum et sPlaceholder (clé du texte d'attente) sont facultatifs
   function SearchField(mcOwner, oApi, tiSearch, nMinimum, sPlaceholder)
   {
      this._nMinimum = nMinimum == undefined ? MIN_CHARACTERS : nMinimum;
      this._sPlaceholder = sPlaceholder == undefined ? "NAME_MINIMUM_CHARACTERS" : sPlaceholder;
      this._mcOwner = mcOwner;
      this._oApi = oApi;
      this._tiSearch = tiSearch;
      this._sQuery = "";
      tiSearch.restrict = dofus.graphics.gapi.controls.inventory.ItemSearch.ALLOWED_CHARACTERS;
      mcOwner.attachMovie("Label","_lblPlaceholder" + tiSearch._name,mcOwner.getNextHighestDepth(),{_x:tiSearch._x,_y:tiSearch._y,styleName:"GreyLeftSmallLabel"});
      this._lblPlaceholder = mcOwner["_lblPlaceholder" + tiSearch._name];
      this._lblPlaceholder.setSize(sPlaceholder == undefined ? PLACEHOLDER_WIDTH : tiSearch._width,PLACEHOLDER_HEIGHT);
      // Posé sur le champ, il laisse passer la souris
   }
   // À appeler quand la fenêtre ajoute ses écouteurs
   function addListeners(bNoFocus)
   {
      this._lblPlaceholder.text = ank.utils.PatternDecoder.combine(this._oApi.lang.getText(this._sPlaceholder,[this._nMinimum]),"n",this._nMinimum < 2);
      this._tiSearch.addEventListener("change",this);
      if(!bNoFocus)
      {
         this._tiSearch.setFocus();
      }
   }
   // Le champ peut partager sa place avec un filtre : caché, il oublie sa recherche
   function show(bShow)
   {
      this._tiSearch._visible = bShow;
      if(bShow)
      {
         this._tiSearch.setFocus();
      }
      else
      {
         this._tiSearch.text = "";
         this.change();
         this._lblPlaceholder._visible = false;
         return undefined;
      }
      this._lblPlaceholder._visible = this._tiSearch.text.length == 0;
   }
   function get isActive()
   {
      return this._sQuery.length >= this._nMinimum;
   }
   // Vide le champ sans prévenir la fenêtre
   function clear()
   {
      this._sQuery = "";
      this._tiSearch.text = "";
      this._lblPlaceholder._visible = true;
   }
   function accepts(sText)
   {
      return this.acceptsNormalized(dofus.utils.TextSearch.normalize(sText));
   }
   function acceptsNormalized(sText)
   {
      return !this.isActive || sText.indexOf(this._sQuery) != -1;
   }
   // Les éléments de la liste dont le texte correspond ; fnText rend le texte d'un élément
   function filter(eaItems, fnText)
   {
      if(!this.isActive)
      {
         return eaItems;
      }
      var eaResult = new ank.utils.ExtendedArray();
      var i = 0;
      while(i < eaItems.length)
      {
         if(this.accepts(fnText(eaItems[i])))
         {
            eaResult.push(eaItems[i]);
         }
         i = i + 1;
      }
      return eaResult;
   }
   function change(oEvent)
   {
      var sText = this._tiSearch.text;
      this._lblPlaceholder._visible = sText.length == 0;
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
}
