export class MenuItem {
  itemId: string;
  name: string;
  description: string;
  price: number;
  category: 'main' | 'side' | 'drink' | 'dessert';
  imageUrl?: string;
  available: boolean;
  familyId: string;         // Menu specific to family
  createdBy: string;        // User ID who created
  createdAt: number;
  updatedAt: number;

  constructor(init?: Partial<MenuItem>) {
    if (init) {
      Object.assign(this, init);
    }
  }

  static createNew(
    name: string,
    description: string,
    price: number,
    category: 'main' | 'side' | 'drink' | 'dessert',
    familyId: string,
    createdBy: string,
    imageUrl?: string
  ): MenuItem {
    const now = Date.now();
    return new MenuItem({
      itemId: `item_${now}_${Math.random().toString(36).substr(2, 9)}`,
      name,
      description,
      price,
      category,
      imageUrl: imageUrl || '',
      available: true,
      familyId,
      createdBy,
      createdAt: now,
      updatedAt: now
    });
  }

  updatePrice(newPrice: number): void {
    this.price = newPrice;
    this.updatedAt = Date.now();
  }

  setAvailability(available: boolean): void {
    this.available = available;
    this.updatedAt = Date.now();
  }

  toDBObject(): any {
    return {
      itemId: this.itemId,
      name: this.name,
      description: this.description,
      price: this.price,
      category: this.category,
      imageUrl: this.imageUrl || '',
      available: this.available,
      familyId: this.familyId,
      createdBy: this.createdBy,
      createdAt: this.createdAt,
      updatedAt: this.updatedAt
    };
  }
}