// Fenêtre d'objets qui montre tout à l'ouverture (étals, magasins). Le bouton « Tout » est géré comme les autres filtres.
class dofus.graphics.gapi.controls.InventoryViewerWithAllFilter extends dofus.graphics.gapi.controls.InventoryViewer
{
   function InventoryViewerWithAllFilter()
   {
      super();
   }
   function getDefaultFilter()
   {
      return dofus.graphics.gapi.controls.InventoryViewer.FILTER_ID_ALL;
   }
   function setPreferedFilter()
   {
      this.setFilter(this.getDefaultFilter());
   }
}
