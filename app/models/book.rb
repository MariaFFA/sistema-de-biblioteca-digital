require "httparty"

class Book < Material
  before_validation :fetch_openlibrary_data, on: :create

  validates :isbn, presence: true, uniqueness: true, length: { is: 13 },
                   format: { with: /\A\d+\z/, message: "deve conter apenas números" }
  validates :numero_de_paginas, presence: true, numericality: { only_integer: true, greater_than: 0 }

  validates :doi, absence: true
  validates :duracao_minutos, absence: true

  private

  def fetch_openlibrary_data
    return unless isbn.present? && (title.blank? || numero_de_paginas.blank?)


    begin
      url = "https://openlibrary.org/api/books?bibkeys=ISBN:#{isbn}&format=json&jscmd=data"
      response = HTTParty.get(url)

      unless response.success?
        Rails.logger.error "API da OpenLibrary falhou: Status #{response.code} para ISBN #{isbn}"
        return
      end

      book_data = response.parsed_response["ISBN:#{isbn}"]

      if book_data
        if self.title.blank? && book_data["title"].present?
          self.title = book_data["title"]
        end

        if self.numero_de_paginas.blank?
          pages_data = nil

          if book_data["number_of_pages"].present?
            pages_data = book_data["number_of_pages"]
          elsif book_data["pagination"].present?
            pages_data = book_data["pagination"].scan(/\d+/).first
          end


          if pages_data.present?
            self.numero_de_paginas = pages_data.to_i
          else
          end
        end
      else
      end

    rescue => e
      Rails.logger.error "Erro ao processar dados da OpenLibrary para ISBN #{isbn}: #{e.message}"
      Rails.logger.error e.backtrace.join("\n")
    end
  end
end
