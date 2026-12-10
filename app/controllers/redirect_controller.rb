class RedirectController < ApplicationController
  # Avatar / "My Profile" target for users whose client cache has no employee
  # record (so the browser cannot build the employee show URL itself).
  # System accounts live in the admin portal; employees go to their own show
  # page; everyone else needs an employee account before they have a profile.
  # Serves Stimulus: users--avatar-popover (fallback link), companies/sidebars
  # (My Profile → Employee fallback).
  def profile
    if current_user.system_role_admin? || current_user.system_role_super_admin?
      redirect_to admin_dashboard_path
    elsif (employee = current_user.employees.kept.first)
      redirect_to company_employee_path(employee.company_id, employee)
    else
      redirect_to root_path, alert: "You need an employee account of a company to see your profile."
    end
  end

  # "Go to Dashboard" from the homepage header (#header-dashboard-link, a plain
  # anchor — no Stimulus request). An account with no accessible company has no
  # dashboard to open, so it goes home with an alert explaining the next step
  # (the homepage reveals New Company for exactly these accounts). While the
  # first-company door is closed, the alert says so instead of telling the user
  # to create a company they cannot create.
  def companies
    redirect_company = current_user.accessible_companies.first

    if redirect_company
      redirect_to company_dashboards_path(redirect_company)
    else
      key = current_user.company_creation_block_reason == :owner_limit ? "redirect.companies.no_company_closed" : "redirect.companies.no_company"
      redirect_to home_path_for_locale, alert: t(key)
    end
  end
end
