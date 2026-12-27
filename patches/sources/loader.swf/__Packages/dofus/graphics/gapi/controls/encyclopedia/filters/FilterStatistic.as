// Valeur minimale d'une caractéristique donnée par l'objet
class dofus.graphics.gapi.controls.encyclopedia.filters.FilterStatistic extends dofus.graphics.gapi.controls.encyclopedia.filters.Filter
{
   var _cbList;
   var _lblInterval;
   var _tiValue;
   var _nDefault;
   var _nCharacteristic;
   var _nValue = 0;
   static var ROW_COUNT = 6;
   static var HIGHEST = 999;
   static var _eaCharacteristics;
   function FilterStatistic()
   {
      super();
   }
   // Caractéristiques qui ont un nom, dans l'ordre d'affichage des effets
   static function getCharacteristics()
   {
      if(_eaCharacteristics == undefined)
      {
         var oLang = _global.API.lang;
         var aEffects = oLang.getValueFromSOXtra("E");
         var oKnown = {};
         _eaCharacteristics = new ank.utils.ExtendedArray();
         for(var k in aEffects)
         {
            var nID = aEffects[k].c;
            var sName = oLang.getValueFromSOLang("CHARACTERISTIC_NAME_" + nID);
            var nPriority = Number(aEffects[k].p);
            if(nID > 0 && sName != undefined)
            {
               if(oKnown[nID] == undefined)
               {
                  oKnown[nID] = {label:sName,id:nID,priority:nPriority,icon:getIcon(nID)};
                  _eaCharacteristics.push(oKnown[nID]);
               }
               else if(nPriority > oKnown[nID].priority)
               {
                  oKnown[nID].priority = nPriority;
               }
            }
         }
         _eaCharacteristics.sortOn("priority",Array.NUMERIC | Array.DESCENDING);
      }
      return _eaCharacteristics;
   }
   static function getIcon(nCharacteristic)
   {
      var sIcon = dofus.datacenter.Effect.getIconName(String(nCharacteristic));
      return sIcon == "" ? undefined : sIcon;
   }
   function initData()
   {
      this._lblInterval.text = "≥";
      this._cbList.mcListParent = "_root";
      this._cbList.rowCount = ROW_COUNT;
      this._cbList.dataProvider = getCharacteristics();
      this.createPlaceholder(this._tiValue,"0");
      this.selectDefault();
   }
   function addListeners()
   {
      this._cbList.addEventListener("itemSelected",this);
   }
   function selectDefault()
   {
      var eaChoices = getCharacteristics();
      this._nCharacteristic = this._nDefault;
      var i = 0;
      while(i < eaChoices.length)
      {
         if(eaChoices[i].id == this._nDefault)
         {
            this._cbList.selectedIndex = i;
         }
         i = i + 1;
      }
   }
   function accepts(oEntry)
   {
      if(this._nValue == 0)
      {
         return true;
      }
      // « undefined >= n » est vrai une fois compilé
      var nValue = getStatistics(oEntry)["c" + this._nCharacteristic];
      return nValue != undefined && nValue >= this._nValue;
   }
   // Le mieux que l'objet puisse donner dans chaque caractéristique
   static function getStatistics(oEntry)
   {
      if(oEntry.statistics == undefined)
      {
         oEntry.statistics = {};
         var aEffects = dofus.utils.ItemStatistics.getBaseEffects(oEntry.id);
         var i = 0;
         while(i < aEffects.length)
         {
            var oText = _global.API.lang.getEffectText(aEffects[i][0]);
            var sKey = "c" + oText.c;
            var nLowest = aEffects[i][1] == undefined ? 0 : aEffects[i][1];
            var nHighest = aEffects[i][2] == undefined ? nLowest : aEffects[i][2];
            var nValue = oText.o == "-" ? - nLowest : nHighest;
            oEntry.statistics[sKey] = (oEntry.statistics[sKey] == undefined ? 0 : oEntry.statistics[sKey]) + nValue;
            i = i + 1;
         }
      }
      return oEntry.statistics;
   }
   function reset()
   {
      this._tiValue.text = "";
      this._nValue = 0;
      this.updatePlaceholder(this._tiValue);
      this.selectDefault();
   }
   function close()
   {
      this._cbList.removeList();
   }
   function itemSelected(oEvent)
   {
      this._nCharacteristic = this._cbList.selectedItem.id;
      if(this._nValue > 0)
      {
         this.notifyChange();
      }
   }
   function change(oEvent)
   {
      this.updatePlaceholder(this._tiValue);
      var nValue = Number(this._tiValue.text);
      nValue = _global.isNaN(nValue) ? 0 : Math.max(0,Math.min(HIGHEST,nValue));
      if(nValue != this._nValue)
      {
         this._nValue = nValue;
         this.notifyChange();
      }
   }
}
