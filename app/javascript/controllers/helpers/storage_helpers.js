// Single source of truth for the storage browser's view preference and the
// icon/colour of each file type. Imported directly by the folders index/show
// controllers (domain helper — not registered on window). See docs/STORAGE.md.

const STORAGE_VIEW_KEY = "storage_view_mode"

/** @returns {"cards"|"list"} the persisted Cards/List choice; Cards by default */
export const storageViewMode = () => (localStorage.getItem(STORAGE_VIEW_KEY) === "list" ? "list" : "cards")

/** @param {"cards"|"list"} view */
export const setStorageViewMode = (view) => localStorage.setItem(STORAGE_VIEW_KEY, view === "list" ? "list" : "cards")

/**
 * Human-readable byte size (1024-based, one decimal past B). Single owner
 * for every storage surface: folder browser, file detail, storage
 * statistics, and the Usage page's Storage Logs.
 * @param {number} bytes
 * @returns {string}
 */
export const storageHumanSize = (bytes) => {
  const n = Number(bytes) || 0
  if (n < 1024) return `${n} B`
  if (n < 1024 * 1024) return `${(n / 1024).toFixed(1)} KB`
  if (n < 1024 ** 3) return `${(n / (1024 * 1024)).toFixed(1)} MB`
  if (n < 1024 ** 4) return `${(n / 1024 ** 3).toFixed(1)} GB`
  return `${(n / 1024 ** 4).toFixed(1)} TB`
}

const EXTENSION_ICONS = {
  jpg: [ "image", "text-primary" ], jpeg: [ "image", "text-primary" ],
  png: [ "image", "text-primary" ], gif: [ "image", "text-primary" ], webp: [ "image", "text-primary" ],
  pdf: [ "picture_as_pdf", "text-danger" ],
  csv: [ "table_chart", "text-success" ], xls: [ "table_chart", "text-success" ],
  xlsx: [ "table_chart", "text-success" ],
  doc: [ "description", "text-info" ], docx: [ "description", "text-info" ],
  txt: [ "description", "text-info" ],
  zip: [ "folder_zip", "text-warning" ], rar: [ "folder_zip", "text-warning" ]
}

const CATEGORY_ICONS = {
  image: [ "image", "text-primary" ],
  pdf: [ "picture_as_pdf", "text-danger" ],
  text: [ "description", "text-info" ],
  archive: [ "folder_zip", "text-warning" ],
  office: [ "description", "text-info" ]
}

/**
 * Material symbol + semantic colour for a stored file. Extension wins (it is
 * more specific than the MIME bucket); `file_category` is the fallback.
 * @param {StoredFile} file
 * @returns {{icon: string, color: string}}
 */
export const storageFileIcon = (file) => {
  const extension = String(file?.extension || "").toLowerCase()
  const [ icon, color ] = EXTENSION_ICONS[extension] || CATEGORY_ICONS[file?.file_category] || [ "draft", "text-muted-foreground" ]
  return { icon, color }
}

/**
 * One folder tile, shared by the roots page and the folder browser so both
 * render the same shape.
 * @param {Folder} folder
 * @returns {string}
 */
export const storageFolderTileHTML = (folder) => `
  <a href="${Helpers.company_folder_path(currentCompany().id, folder.id)}" data-storage-item="folder"
    class="flex flex-col overflow-hidden rounded-xl border border-line bg-card hover:bg-muted cursor-pointer">
    <div class="flex aspect-square items-center justify-center border-b border-line bg-muted">
      <span class="material-symbols-outlined text-warning text-[56px]">folder</span>
    </div>
    <div class="min-w-0 p-2.5">
      <p class="text-sm font-medium text-foreground line-clamp-2 break-all">${escapeHtml(folder.name)}</p>
      <p class="mt-0.5 text-xs text-muted-foreground">${translate("Folder")}</p>
    </div>
  </a>
`
