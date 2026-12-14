import Companies_LayoutController from "controllers/companies/layout_controller"
import Companies_Folders_NewModalController from "controllers/companies/folders/new_modal_controller"
import { storageFolderTileHTML } from "controllers/helpers/storage_helpers"

export default class Companies_Folders_IndexController extends Companies_LayoutController {
  // Storage roots — buckets list, navigation only. Inside-folder browsing,
  // upload and delete live on the folder show page.
  // Depends on BE: Companies::FoldersController#index (roots)
  // Endpoints: GET <pathname>.json
  // Docs: docs/STORAGE.md

  /** @type {Folder[]} */ folders = []

  async connect() {
    super.connect()

    try {
      /** @type {{ folders: Folder[] }} */
      const response = await fetchJson(`${pathname()}.json`)
      this.folders = response.folders || []
    } catch (error) {
      toast({ type: "error", message: `${translate("Failed to load folders")}: ${error.errors?.join(", ") || error.message}` })
    }

    poll(() => {
      if (this.hasContentTarget) {
        this.contentTarget.classList.add("flex", "flex-col", "flex-1")
        this.renderContent()
        return true
      }
      return false
    })
  }

  openNewModal() {
    window.pendingFolderParentId = null
    openModal({ html: `<div data-controller="${identifier(Companies_Folders_NewModalController)}"></div>` })
  }

  contentHTML() {
    return `
      <div class="p-4 flex-1 flex flex-col">
        <div class="p-4 bg-card rounded-xl border border-line flex-1" data-storage-panel>
          <div class="flex items-center justify-between mb-4">
            <div class="flex items-center gap-2">
              <h2 class="text-lg font-bold text-foreground">${translate("Folders")}</h2>
              ${pageHelp("folders")}
            </div>
            <button type="button" data-action="click->${this.identifier}#openNewModal"
              class="flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg text-sm font-medium cursor-pointer">
              <span class="material-symbols-outlined text-[20px]">add</span>
              ${translate("New Folder")}
            </button>
          </div>

          <div class="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4 2xl:grid-cols-6">
            ${this.folders.map((f) => storageFolderTileHTML(f)).join("")}
          </div>

          ${this.folders.length === 0 ? `
            <div class="flex flex-col items-center gap-2 rounded-xl border border-dashed border-line bg-muted/40 py-12 text-center" data-storage-empty>
              <span class="material-symbols-outlined text-5xl text-muted-foreground">folder_open</span>
              <p class="text-sm font-medium text-foreground">${translate("No folders yet")}</p>
              <p class="text-xs text-muted-foreground">${translate("Use New Folder to create your first storage folder.")}</p>
            </div>
          ` : ""}
        </div>
      </div>
    `
  }
}
