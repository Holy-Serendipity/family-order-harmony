/**
 * Input validation utilities for HarmonyOS app
 */

export class ValidationUtils {

  /**
   * Validate email format
   * @param email - Email address to validate
   * @returns True if email is valid
   */
  static isValidEmail(email: string): boolean {
    if (!email || typeof email !== 'string') return false;

    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email.trim());
  }

  /**
   * Validate password strength
   * @param password - Password to validate
   * @returns Object with validation results
   */
  static validatePassword(password: string): {
    isValid: boolean;
    errors: string[];
  } {
    const errors: string[] = [];

    if (!password || password.length < 8) {
      errors.push('Password must be at least 8 characters long');
    }

    if (!/[A-Z]/.test(password)) {
      errors.push('Password must contain at least one uppercase letter');
    }

    if (!/[a-z]/.test(password)) {
      errors.push('Password must contain at least one lowercase letter');
    }

    if (!/\d/.test(password)) {
      errors.push('Password must contain at least one number');
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }

  /**
   * Validate menu item form data
   * @param name - Item name
   * @param description - Item description
   * @param price - Item price as string
   * @returns Object with validation results
   */
  static validateMenuItem(name: string, description: string, price: string): {
    isValid: boolean;
    errors: string[];
  } {
    const errors: string[] = [];

    if (!name || !name.trim()) {
      errors.push('Name is required');
    } else if (name.trim().length < 2) {
      errors.push('Name must be at least 2 characters long');
    }

    if (!description || !description.trim()) {
      errors.push('Description is required');
    } else if (description.trim().length < 10) {
      errors.push('Description must be at least 10 characters long');
    }

    if (!price || !price.trim()) {
      errors.push('Price is required');
    } else {
      const priceNum = parseFloat(price);
      if (isNaN(priceNum)) {
        errors.push('Price must be a valid number');
      } else if (priceNum <= 0) {
        errors.push('Price must be greater than 0');
      } else if (priceNum > 1000) {
        errors.push('Price cannot exceed $1000');
      }
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }

  /**
   * Validate order special instructions
   * @param instructions - Special instructions text
   * @returns Object with validation results
   */
  static validateSpecialInstructions(instructions: string): {
    isValid: boolean;
    errors: string[];
  } {
    const errors: string[] = [];

    if (instructions && instructions.length > 500) {
      errors.push('Special instructions cannot exceed 500 characters');
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }

  /**
   * Validate invite code format
   * @param code - Invite code to validate
   * @returns True if code is valid format
   */
  static isValidInviteCode(code: string): boolean {
    if (!code || typeof code !== 'string') return false;

    // Invite codes are 8-character alphanumeric
    const codeRegex = /^[A-Z0-9]{8}$/;
    return codeRegex.test(code.trim().toUpperCase());
  }

  /**
   * Validate family name
   * @param familyName - Family name to validate
   * @returns Object with validation results
   */
  static validateFamilyName(familyName: string): {
    isValid: boolean;
    errors: string[];
  } {
    const errors: string[] = [];

    if (!familyName || !familyName.trim()) {
      errors.push('Family name is required');
    } else if (familyName.trim().length < 2) {
      errors.push('Family name must be at least 2 characters long');
    } else if (familyName.trim().length > 50) {
      errors.push('Family name cannot exceed 50 characters');
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }

  /**
   * Validate display name
   * @param displayName - Display name to validate
   * @returns Object with validation results
   */
  static validateDisplayName(displayName: string): {
    isValid: boolean;
    errors: string[];
  } {
    const errors: string[] = [];

    if (!displayName || !displayName.trim()) {
      errors.push('Display name is required');
    } else if (displayName.trim().length < 2) {
      errors.push('Display name must be at least 2 characters long');
    } else if (displayName.trim().length > 30) {
      errors.push('Display name cannot exceed 30 characters');
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }

  /**
   * Sanitize user input to prevent XSS
   * @param input - User input string
   * @returns Sanitized string
   */
  static sanitizeInput(input: string): string {
    if (!input || typeof input !== 'string') return '';

    // Basic XSS prevention - remove script tags and dangerous characters
    return input
      .replace(/<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi, '')
      .replace(/[<>"'`]/g, '')
      .trim();
  }

  /**
   * Validate quantity (positive integer)
   * @param quantity - Quantity to validate
   * @returns True if quantity is valid
   */
  static isValidQuantity(quantity: number): boolean {
    return Number.isInteger(quantity) && quantity > 0 && quantity <= 99;
  }
}