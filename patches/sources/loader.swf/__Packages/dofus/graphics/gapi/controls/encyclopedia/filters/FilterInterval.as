// Intervalle de niveaux : l'élément entier doit y tenir
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterInterval extends dofus.graphics.gapi.controls.encyclopedia.filters.Filter
{
   var _lblInterval;
   var _lblName;
   var _tiMax;
   var _tiMin;
   var _nMin;
   var _nMax;
   // Bornes de départ : la liste s'ouvre avec _nInitialMax, « réinitialiser » revient à _nHighest
   var _nHighest;
   var _nInitialMax;
   static var LOWEST = 1;
   function FilterInterval()
   {
      super();
   }
   function createChildren()
   {
      this._nMin = LOWEST;
      this._nMax = this._nInitialMax == undefined ? this._nHighest : this._nInitialMax;
      super.createChildren();
   }
   function initData()
   {
      this._lblName.text = this.api.lang.getText("LEVEL");
      this._lblInterval.text = this.api.lang.getText("TO_RANGE");
      this.createPlaceholder(this._tiMin,String(this._nMin));
      this.createPlaceholder(this._tiMax,String(this._nMax));
   }
   function accepts(oEntry)
   {
      return oEntry.minLevel >= this._nMin && oEntry.maxLevel <= this._nMax;
   }
   function reset()
   {
      this._tiMin.text = "";
      this._tiMax.text = "";
      this._nMin = LOWEST;
      this._nMax = this._nHighest;
      this["_lblPlaceholder_tiMax"].text = String(this._nMax);
      this.updatePlaceholder(this._tiMin);
      this.updatePlaceholder(this._tiMax);
   }
   function change(oEvent)
   {
      this.updatePlaceholder(this._tiMin);
      this.updatePlaceholder(this._tiMax);
      var nMin = this.readBound(this._tiMin,LOWEST);
      var nMax = this._nMax;
      if(oEvent.target == this._tiMax)
      {
         // Effacer le champ rend toute la plage, pas seulement le niveau du joueur
         this["_lblPlaceholder_tiMax"].text = String(this._nHighest);
         nMax = this.readBound(this._tiMax,this._nHighest);
      }
      if(nMin != this._nMin || nMax != this._nMax)
      {
         this._nMin = nMin;
         this._nMax = nMax;
         this.notifyChange();
      }
   }
   function readBound(tiField, nDefault)
   {
      var nValue = Number(tiField.text);
      if(tiField.text == "" || _global.isNaN(nValue))
      {
         return nDefault;
      }
      return Math.max(LOWEST,Math.min(this._nHighest,nValue));
   }
}
