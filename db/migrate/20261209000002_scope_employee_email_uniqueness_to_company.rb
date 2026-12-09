# frozen_string_literal: true

# Employee email is a company-scoped contact field, not a global identity. The
# same person can be an employee of two different companies (one User can be
# linked to both employee records), so uniqueness is scoped to the company.
class ScopeEmployeeEmailUniquenessToCompany < ActiveRecord::Migration[8.1]
  def change
    remove_index :employees, name: "index_employees_on_email"

    add_index :employees, [ :company_id, :email ],
      unique: true,
      where: "email IS NOT NULL",
      name: "index_employees_on_company_id_and_email"
  end
end
