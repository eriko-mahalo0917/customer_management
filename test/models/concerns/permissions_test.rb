require "test_helper"

class PermissionsTest < ActiveSupport::TestCase
  test "顧客の登録と編集は、経理だけができない" do
    assert users(:admin).can_edit_customers?
    assert users(:staff).can_edit_customers?
    assert_not users(:accounting).can_edit_customers?
    assert users(:operator).can_edit_customers?
  end

  test "顧客の削除は、管理者だけができる" do
    assert users(:admin).can_delete_customers?
    assert_not users(:staff).can_delete_customers?
    assert_not users(:accounting).can_delete_customers?
    assert_not users(:operator).can_delete_customers?
  end

  test "利用者の管理は、管理者だけができる" do
    assert users(:admin).can_manage_users?
    assert_not users(:staff).can_manage_users?
    assert_not users(:accounting).can_manage_users?
    assert_not users(:operator).can_manage_users?
  end
end
