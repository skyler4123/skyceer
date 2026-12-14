// Single source of truth for the storage browser's view preference and the
// icon/colour of each file type. Imported directly by the folders index/show
// controllers (domain helper — not registered on window). See docs/STORAGE.md.

const STORAGE_VIEW_KEY = "storage_view_mode"

/** @returns {"cards"|"list"} the persisted Cards/List choice; Cards by default */
export const storageViewMode = () => (localStorage.getItem(STORAGE_VIEW_KEY) === "list" ? "list" : "cards")

/** @param {"cards"|"list"} view */
export const setStorageViewMode = (view) => localStorage.setItem(STORAGE_VIEW_KEY, view === "list" ? "list" : "cards")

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
