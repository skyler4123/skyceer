import Companies_LayoutController from "controllers/companies/layout_controller"
import Companies_Folders_NewModalController from "controllers/companies/folders/new_modal_controller"
import { storageFileIcon, storageFolderTileHTML, storageViewMode, setStorageViewMode } from "controllers/helpers/storage_helpers"

export default class Companies_Folders_ShowController extends Companies_LayoutController {
  // Folder detail — toolbar (Cards/List toggle, upload, new folder, delete),
  // thumbnail browser, breadcrumb and the single guarded Delete button.
  // Depends on BE: Companies::FoldersController#show (folder + subfolders + paged files + breadcrumbs), #destroy
  //               Companies::StoredFilesController#create (multipart)
  // Endpoints: GET <pathname>.json[?page=N], DELETE <pathname>.json, POST /stored_files
  // Browser storage: localStorage "storage_view_mode" (functional UI preference)
  // Docs: docs/STORAGE.md

  static targets = ["fileInput"]

  /** @type {Folder | null} */ folder = null
  /** @type {Folder[]} */ subfolders = []
  /** @type {StoredFile[]} */ files = []
  /** @type {Folder[]} */ breadcrumbs = []
  /** @type {Object} */ pagination = {}
  /** @type {"cards"|"list"} */ view = "cards"
  /** Counter so dragenter/dragleave over children do not flicker the overlay */
  dragDepth = 0

  async connect() {
    super.connect()

    this.view = storageViewMode()

    try {
      /** @type {{ folder: Folder, subfolders: Folder[], files: StoredFile[], pagination: Object, breadcrumbs: Folder[] }} */
      const response = await fetchJson(`${pathname()}.json${window.location.search}`)
      this.folder = response.folder
      this.subfolders = response.subfolders || []
      this.files = response.files || []
      this.pagination = response.pagination || {}
      this.breadcrumbs = response.breadcrumbs || []
    } catch (error) {
      toast({ type: "error", message: `${translate("Failed to load folder")}: ${error.errors?.join(", ") || error.message}` })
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

  renderContent() {
    super.renderContent()
    this.wireThumbnails()
  }

  openNewModal() {
    window.pendingFolderParentId = this.folder?.id || null
    openModal({ html: `<div data-controller="${identifier(Companies_Folders_NewModalController)}"></div>` })
  }

  browse(event) {
    // Programmatic input.click() bubbles back to the button handler — ignore it.
    if (!this.hasFileInputTarget || event.target === this.fileInputTarget) return
    this.fileInputTarget.click()
  }

  setView(event) {
    event.preventDefault()
    const view = event.currentTarget.dataset.view === "list" ? "list" : "cards"
    if (view === this.view) return

    this.view = view
    setStorageViewMode(view)
    this.renderContent()
  }

  async handleUpload() {
    const input = this.fileInputTarget
    if (!input.files || input.files.length === 0) return

    await this.uploadFiles(input.files)
    input.value = "" // allow re-picking the same file after a failure
  }

  async uploadFiles(fileList) {
    if (!this.folder) {
      toast({ type: "error", message: translate("Select a folder before uploading") })
      return
    }

    const files = Array.from(fileList || [])
    if (files.length === 0) return

    let uploaded = 0
    for (const file of files) {
      const data = new FormData()
      data.append("stored_file[folder_id]", this.folder.id)
      data.append("stored_file[name]", file.name)
      data.append("stored_file[file]", file)
      try {
        await fetchJson(Helpers.create_company_stored_files_path(currentCompany().id), {
          method: "POST",
          body: data
        })
        uploaded += 1
      } catch (error) {
        toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to upload file") })
      }
    }

    if (uploaded > 0) reloadThenToast({ type: "success", message: `${translate("Uploaded")}: ${uploaded}` })
  }

  isFileDrag(event) {
    return Array.from(event.dataTransfer?.types || []).includes("Files")
  }

  handleDragEnter(event) {
    if (!this.isFileDrag(event)) return
    event.preventDefault()
    this.dragDepth += 1
    this.setDropActive(true)
  }

  handleDragOver(event) {
    if (!this.isFileDrag(event)) return
    event.preventDefault()
    if (event.dataTransfer) event.dataTransfer.dropEffect = "copy"
  }

  handleDragLeave(event) {
    if (!this.isFileDrag(event)) return
    this.dragDepth = Math.max(this.dragDepth - 1, 0)
    if (this.dragDepth === 0) this.setDropActive(false)
  }

  async handleDrop(event) {
    if (!this.isFileDrag(event)) return
    event.preventDefault()
    this.dragDepth = 0
    this.setDropActive(false)

    await this.uploadFiles(event.dataTransfer.files)
  }

  setDropActive(active) {
    const overlay = this.contentTarget.querySelector("[data-storage-drop-overlay]")
    if (!overlay) return

    overlay.classList.toggle("hidden", !active)
    overlay.classList.toggle("flex", active)
  }

  async deleteFolder(event) {
    event.preventDefault()
    if (!confirm(`${this.folder?.name}?`)) return
    try {
      await fetchJson(`${pathname()}.json`, { method: "DELETE" })
      const crumbs = this.breadcrumbs.filter((b) => b.id !== this.folder?.id)
      const parent = crumbs[crumbs.length - 1]
      window.location.href = parent
        ? Helpers.company_folder_path(currentCompany().id, parent.id)
        : Helpers.company_folders_path(currentCompany().id)
    } catch (error) {
      toast({ type: "error", message: error.errors?.join(", ") || translate("Failed to delete folder") })
    }
  }

  openRow(event) {
    if (event.target.closest("a, button")) return
    const href = event.currentTarget.dataset.href
    if (href) window.location.href = href
  }

  wireThumbnails() {
    // A broken representation URL must never leave a broken image icon: hide
    // it and reveal the category icon rendered beside it.
    this.contentTarget.querySelectorAll("img[data-storage-thumb]").forEach((img) => {
      img.addEventListener("error", () => {
        img.classList.add("hidden")
        const fallback = img.parentElement?.querySelector("[data-storage-icon-fallback]")
        if (fallback) fallback.classList.remove("hidden")
      }, { once: true })
    })
  }

  breadcrumbHTML() {
    const home = `<a href="${Helpers.company_folders_path(currentCompany().id)}" class="text-primary hover:underline cursor-pointer">${translate("Home")}</a>`
    const trail = this.breadcrumbs.map((b) => {
      const current = b.id === this.folder?.id
      const label = escapeHtml(b.name)
      return current
        ? `<span class="text-foreground font-medium">${label}</span>`
        : `<a href="${Helpers.company_folder_path(currentCompany().id, b.id)}" class="text-primary hover:underline cursor-pointer">${label}</a>`
    }).join(`<span class="text-muted-foreground/60 mx-1">/</span>`)
    return `<nav class="flex items-center gap-1 text-sm mb-4">${home}<span class="text-muted-foreground/60 mx-1">/</span>${trail}</nav>`
  }

  contentHTML() {
    if (!this.folder) return `<div class="p-4 text-sm text-muted-foreground">${translate("Loading...")}</div>`

    return `
      <div class="p-4 flex-1 flex flex-col">
        <div class="relative p-4 bg-card rounded-xl border border-line flex-1 flex flex-col" data-storage-panel
          data-action="dragenter->${this.identifier}#handleDragEnter dragover->${this.identifier}#handleDragOver dragleave->${this.identifier}#handleDragLeave drop->${this.identifier}#handleDrop">
          <div data-storage-drop-overlay class="pointer-events-none absolute inset-2 z-10 hidden items-center justify-center rounded-xl border-2 border-dashed border-primary bg-primary/10">
            <span class="flex items-center gap-2 text-sm font-medium text-primary">
              <span class="material-symbols-outlined text-[20px]">upload</span>
              ${translate("Drop files to upload")}
            </span>
          </div>
          ${this.toolbarHTML()}
          ${this.breadcrumbHTML()}
          ${this.view === "list" ? this.listHTML() : this.cardsHTML()}
          ${this.paginationHTML()}
          ${this.emptyHTML()}
        </div>
      </div>
    `
  }

  emptyHTML() {
    if (this.subfolders.length > 0 || this.fileCount() > 0) return ""

    return `
      <div class="flex flex-col items-center gap-3 rounded-xl border border-dashed border-line bg-muted/40 py-12 text-center" data-storage-empty>
        <span class="material-symbols-outlined text-5xl text-muted-foreground">folder_open</span>
        <p class="text-sm font-medium text-foreground">${translate("This folder is empty")}</p>
        <p class="text-xs text-muted-foreground">${translate("Upload your first file to get started")}</p>
        <button type="button" data-action="click->${this.identifier}#browse"
          class="flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg text-sm font-medium cursor-pointer">
          <span class="material-symbols-outlined text-[20px]">upload</span>
          ${translate("Upload your first file")}
        </button>
      </div>
    `
  }

  paginationHTML() {
    if ((this.pagination?.last || 1) <= 1) return ""

    return `<div class="flex justify-center pt-6" data-storage-pagination>${pagination(this.pagination)}</div>`
  }

  fileCount() {
    return Number.isInteger(this.pagination?.count) ? this.pagination.count : this.files.length
  }

  toolbarHTML() {
    const fileCount = this.fileCount()

    return `
      <div class="mb-4 flex flex-wrap items-start justify-between gap-3" data-storage-toolbar>
        <div class="flex min-w-0 items-center gap-3">
          <span class="material-symbols-outlined text-warning text-[28px]">folder</span>
          <div class="min-w-0">
            <h2 class="text-lg font-bold text-foreground truncate">${escapeHtml(this.folder.name)}</h2>
            <p class="text-xs text-muted-foreground">${this.subfolders.length} ${translate("Folders").toLowerCase()} · ${fileCount} ${translate("Files").toLowerCase()}</p>
          </div>
        </div>
        <div class="flex flex-wrap items-center gap-2">
          ${this.viewToggleHTML()}
          <input type="file" name="file" multiple class="sr-only"
            data-${this.identifier}-target="fileInput"
            data-action="change->${this.identifier}#handleUpload" />
          <button type="button" data-action="click->${this.identifier}#browse"
            class="flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg text-sm font-medium cursor-pointer">
            <span class="material-symbols-outlined text-[20px]">upload</span>
            ${translate("Upload Files")}
          </button>
          <button type="button" data-action="click->${this.identifier}#openNewModal"
            class="flex items-center gap-2 px-4 py-2 bg-primary hover:bg-primary/90 text-primary-foreground rounded-lg text-sm font-medium cursor-pointer">
            <span class="material-symbols-outlined text-[20px]">add</span>
            ${translate("New Folder")}
          </button>
          <button type="button" data-action="click->${this.identifier}#deleteFolder"
            class="flex items-center gap-2 px-4 py-2 bg-danger hover:bg-danger/90 text-danger-foreground rounded-lg text-sm font-medium cursor-pointer">
            <span class="material-symbols-outlined text-[20px]">delete</span>
            ${translate("Delete")}
          </button>
        </div>
      </div>
    `
  }

  viewToggleHTML() {
    return `
      <div class="inline-flex items-center overflow-hidden rounded-lg border border-line" role="group" aria-label="${translate("View")}">
        ${this.viewButtonHTML("cards", "grid_view", translate("Cards"), translate("Cards view"))}
        ${this.viewButtonHTML("list", "view_list", translate("List"), translate("List view"))}
      </div>
    `
  }

  viewButtonHTML(view, icon, label, hint) {
    const active = this.view === view
    const classes = active
      ? "bg-primary text-primary-foreground"
      : "bg-card text-muted-foreground hover:bg-muted"

    return `
      <button type="button" data-view="${view}" aria-pressed="${active}"
        data-action="click->${this.identifier}#setView"
        class="flex items-center gap-1.5 px-3 py-2 text-sm font-medium cursor-pointer ${classes}"
        ${tooltip(hint)}>
        <span class="material-symbols-outlined text-[18px]">${icon}</span>
        ${label}
      </button>
    `
  }

  cardsHTML() {
    const folders = this.subfolders.map((folder) => this.folderTileHTML(folder)).join("")
    const files = this.files.map((file) => this.fileTileHTML(file)).join("")

    return `<div class="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4 2xl:grid-cols-6" data-storage-view="cards">${folders}${files}</div>`
  }

  folderTileHTML(folder) {
    return storageFolderTileHTML(folder)
  }

  fileTileHTML(file) {
    return `
      <a href="${Helpers.company_stored_file_path(currentCompany().id, file.id)}"
        data-storage-item="file" data-storage-category="${file.file_category}"
        class="flex flex-col overflow-hidden rounded-xl border border-line bg-card hover:bg-muted cursor-pointer">
        <div class="relative flex aspect-square items-center justify-center overflow-hidden border-b border-line bg-muted">
          ${this.previewHTML(file)}
        </div>
        <div class="min-w-0 p-2.5">
          <p class="text-sm font-medium text-foreground line-clamp-2 break-all">${escapeHtml(file.name)}</p>
          <p class="mt-0.5 text-xs text-muted-foreground">${this.fileMeta(file)}</p>
        </div>
      </a>
    `
  }

  previewHTML(file) {
    const { icon, color } = storageFileIcon(file)

    if (!file.thumb_url) {
      return `<span data-storage-icon="${file.file_category}" class="material-symbols-outlined ${color} text-[56px]">${icon}</span>`
    }

    return `
      <img data-storage-thumb src="${escapeHtml(file.thumb_url)}" alt="" loading="lazy" class="h-full w-full object-cover" />
      <span data-storage-icon-fallback class="hidden">
        <span class="material-symbols-outlined ${color} text-[56px]">${icon}</span>
      </span>
    `
  }

  fileMeta(file) {
    const extension = String(file.extension || "").toUpperCase()
    return `${this.humanSize(file.file_size)}${extension ? ` · ${escapeHtml(extension)}` : ""}`
  }

  listHTML() {
    const rows = [
      ...this.subfolders.map((folder) => this.folderRowHTML(folder)),
      ...this.files.map((file) => this.fileRowHTML(file))
    ].join("")

    return `
      <div class="overflow-x-auto" data-storage-view="list">
        <table class="w-full text-left border-collapse">
          <thead>
            <tr class="text-xs font-medium uppercase text-muted-foreground border-b border-line">
              <th class="py-3 pl-2 pr-4 font-medium">${translate("Name")}</th>
              <th class="hidden sm:table-cell px-4 py-3 font-medium">${translate("Type")}</th>
              <th class="hidden md:table-cell px-4 py-3 font-medium">${translate("Size")}</th>
              <th class="hidden lg:table-cell px-4 py-3 font-medium">${translate("Modified")}</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-line">${rows}</tbody>
        </table>
      </div>
    `
  }

  folderRowHTML(folder) {
    const href = Helpers.company_folder_path(currentCompany().id, folder.id)

    return `
      <tr class="hover:bg-muted/50 cursor-pointer" data-storage-item="folder" data-href="${href}"
        data-action="click->${this.identifier}#openRow">
        <td class="py-2 pl-2 pr-4">
          <a href="${href}" class="flex min-w-0 items-center gap-3">
            ${this.rowThumbHTML({ icon: "folder", color: "text-warning" })}
            <span class="text-sm font-medium text-foreground truncate">${escapeHtml(folder.name)}</span>
          </a>
        </td>
        <td class="hidden sm:table-cell px-4 py-2 text-sm text-muted-foreground">${translate("Folder")}</td>
        <td class="hidden md:table-cell px-4 py-2 text-sm text-muted-foreground">—</td>
        <td class="hidden lg:table-cell px-4 py-2 text-sm text-muted-foreground">${this.modifiedLabel(folder)}</td>
      </tr>
    `
  }

  fileRowHTML(file) {
    const href = Helpers.company_stored_file_path(currentCompany().id, file.id)
    const { icon, color } = storageFileIcon(file)
    const extension = String(file.extension || "").toUpperCase()

    return `
      <tr class="hover:bg-muted/50 cursor-pointer" data-storage-item="file"
        data-storage-category="${file.file_category}" data-href="${href}"
        data-action="click->${this.identifier}#openRow">
        <td class="py-2 pl-2 pr-4">
          <a href="${href}" class="flex min-w-0 items-center gap-3">
            ${this.rowThumbHTML({ icon, color, thumb: file.thumb_url, category: file.file_category })}
            <span class="text-sm font-medium text-foreground truncate">${escapeHtml(file.name)}</span>
          </a>
        </td>
        <td class="hidden sm:table-cell px-4 py-2 text-sm text-muted-foreground">${extension ? escapeHtml(extension) : "—"}</td>
        <td class="hidden md:table-cell px-4 py-2 text-sm text-muted-foreground">${this.humanSize(file.file_size)}</td>
        <td class="hidden lg:table-cell px-4 py-2 text-sm text-muted-foreground">${this.modifiedLabel(file)}</td>
      </tr>
    `
  }

  rowThumbHTML({ icon, color, thumb = null, category = null }) {
    const media = thumb
      ? `<img data-storage-thumb src="${escapeHtml(thumb)}" alt="" loading="lazy" class="h-full w-full object-cover" />
         <span data-storage-icon-fallback class="hidden">
           <span class="material-symbols-outlined ${color} text-[22px]">${icon}</span>
         </span>`
      : `<span ${category ? `data-storage-icon="${category}"` : ""} class="material-symbols-outlined ${color} text-[22px]">${icon}</span>`

    return `<span class="flex h-10 w-10 shrink-0 items-center justify-center overflow-hidden rounded-lg border border-line bg-muted">${media}</span>`
  }

  modifiedLabel(record) {
    return record?.updated_at ? Helpers.companyTime(record.updated_at) : "—"
  }

  humanSize(bytes) {
    const n = Number(bytes) || 0
    if (n < 1024) return `${n} B`
    if (n < 1024 * 1024) return `${(n / 1024).toFixed(1)} KB`
    return `${(n / 1024 / 1024).toFixed(1)} MB`
  }
}
