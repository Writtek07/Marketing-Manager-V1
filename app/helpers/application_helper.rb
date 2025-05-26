module ApplicationHelper
  def nav_link_to(name, path)
    active = current_page?(path) || request.path == path
    classes = "block text-gray-700 hover:text-blue-700 dark:text-gray-400 dark:hover:text-white"
    active_classes = "block rounded text-blue-700 dark:text-blue-500"
    active ? active_classes : classes
  end
end
