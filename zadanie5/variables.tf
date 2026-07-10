#zadanie5/variables.tf  

variable "any_string" {
  type        = string
  description = "любая строка"
  default     = "lowercase only"

  validation {
    # Строка не должна содержать заглавных букв A-Z
    condition     = can(regex("^[^A-Z]*$", var.any_string))
    error_message = "String must not contain uppercase letters."
  }
}

variable "in_the_end_there_can_be_only_one" {
  description = "Who is better Connor or Duncan?"
  type = object({
    Dunkan = optional(bool)
    Connor = optional(bool)
  })

  default = {
    Dunkan = true
    Connor = false
  }

  validation {
    condition = (
      var.in_the_end_there_can_be_only_one.Dunkan !=
      var.in_the_end_there_can_be_only_one.Connor
    )
    error_message = "There can be only one MacLeod."
  }
}