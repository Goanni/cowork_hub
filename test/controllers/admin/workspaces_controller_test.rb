require "test_helper"

class Admin::WorkspacesControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get admin_workspaces_new_url
    assert_response :success
  end

  test "should get create" do
    get admin_workspaces_create_url
    assert_response :success
  end

  test "should get edit" do
    get admin_workspaces_edit_url
    assert_response :success
  end

  test "should get update" do
    get admin_workspaces_update_url
    assert_response :success
  end
end
