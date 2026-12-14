---
published: true
author: 40tude
lang: en-US
layout: default
title: "Understanding Gradient Descent in N Dimensions - 01"
description: "Gradient descent in N dimensions: feature normalization, a complete Python example, vector notation with one update by hand, high dimensions."
image: docs/09_ml_ai/002_gradient_descent/assets/img00.webp
twitter:
  card: summary_large_image
parent: "ML & AI"
math: mathjax
date:               2025-11-24 16:01:00 +0000
last_modified_date: 2026-12-14 12:48:43
# nav_order: 9
---

# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }




## Episode 01
{: .no_toc .fs-5 }


{: .note }
> This post is a series of **2 episodes** on gradient descent in N dimensions. It is also the third and last part of a series on gradient descent that starts with [Part 1]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent.md%}){:target="_blank"}.
>
> * [Episode 00]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd.md%}): from a laser to a model, the gradient as a vector, N independent dials and the scale problem.
> * [Episode 01]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd_01.md%}) **(you are here)**: feature normalization, a complete Python example, vector notation with one update by hand, and high dimensions.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## TL;DR
{: .no_toc }

* Feature normalization ensures all parameters contribute fairly
* Standardization (z-score) is usually preferred over min-max scaling, because it is less sensitive to outliers
* With normalized features, the learning rate can be 1000x larger and the cost drops much faster
* In vector notation, one line updates all the weights at once: $$\mathbf{w} := \mathbf{w} - \alpha \cdot \nabla C(\mathbf{w})$$
* The same algorithm works with 10,000 features, but it needs more data and faster variants


<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img32.webp"
    alt="Two plots of cost convergence over 1000 iterations: with normalization the cost drops almost instantly, without it slowly"
    style="max-width: 100%; height: auto;"
/>
<figcaption>Gradient descent with and without normalization.</figcaption>
</figure>




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Table of Contents
{: .no_toc .text-delta}

- TOC
{:toc}




In the [previous episode]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd.md%}), we moved from adjusting a laser to building a model with N weights. We saw that the gradient becomes a vector with N components, and that gradient descent zigzags when the features live on different scales. Now, let's fix that with feature normalization, then write everything in vector notation and make one update by hand.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Feature Normalization

The idea is simple: **put all features on the same scale** before training.

The most common method is called **standardization** (also known as z-score normalization):

$$x_i\_normalized = \frac{x_i - \mu_i}{\sigma_i}$$

Where:
- $$\mu_i$$ is the mean of feature $$i$$
- $$\sigma_i$$ is the standard deviation of feature $$i$$

After standardization, each feature has:
- Mean = 0
- Standard deviation = 1

This puts all features on equal footing. Now the gradients reflect the **true importance** of each feature, not just their relative scales.

**Side Note:** Another popular method is min-max scaling where we write

$$x_i\_normalized = \frac{x_i - \min(x_i)}{\max(x_i) - \min(x_i)}$$

Sorry to insist. Do **NOT** look at the formula. Read it, explain it to yourself and say it loud. Formulas tell stories that we must learn to appreciate. Here the formula explains that it scales all features to the range [0, 1].

***Which one to use?***
Standardization is generally preferred because it handles outliers. Outliers are the guys that are very far from average. Think of Victor Wembanyama, 2.24m, in a bus of supporters. Anyway, standardization is better because it is less sensitive to the exact min/max values in our dataset.


<!-- ###################################################################### -->
### Let's play with Python
{: .no_toc }

Let's build a complete example with real code to predict student exam scores. We'll predict final exam scores based on four features, and we'll compare gradient descent **with** and **without** feature normalization.

```python
import numpy as np
import matplotlib.pyplot as plt

# Set random seed for reproducibility
np.random.seed(42)

# Generate synthetic student data
n_students = 100

# Features with different scales
study_hours = np.random.uniform(0, 20, n_students)          # 0-20 range
sleep_hours = np.random.uniform(4, 10, n_students)          # 4-10 range
classes_missed = np.random.randint(0, 15, n_students)       # 0-15 range
previous_score = np.random.uniform(40, 100, n_students)     # 40-100 range

# True relationship (with some noise)
# exam_score = 2*study + 5*sleep - 3*missed + 0.3*previous + noise
exam_score = (2 * study_hours +
              5 * sleep_hours -
              3 * classes_missed +
              0.3 * previous_score +
              np.random.normal(0, 5, n_students))

# Combine features into a matrix
X = np.column_stack([study_hours, sleep_hours, classes_missed, previous_score])
y = exam_score

# Add bias term (column of ones)
X = np.column_stack([np.ones(n_students), X])

print("Feature ranges (before normalization):")
print(f"Study hours: [{study_hours.min():.1f}, {study_hours.max():.1f}]")
print(f"Sleep hours: [{sleep_hours.min():.1f}, {sleep_hours.max():.1f}]")
print(f"Classes missed: [{classes_missed.min()}, {classes_missed.max()}]")
print(f"Previous score: [{previous_score.min():.1f}, {previous_score.max():.1f}]")
print()

# Function to perform gradient descent
def gradient_descent(X, y, learning_rate, n_iterations):
    """
    Perform gradient descent on the dataset.

    Args:
        X: Feature matrix (n_samples, n_features)
        y: Target vector (n_samples,)
        learning_rate: Step size alpha
        n_iterations: Number of iterations

    Returns:
        weights: Final weight vector
        cost_history: Cost at each iteration
    """
    n_samples, n_features = X.shape
    weights = np.zeros(n_features)
    cost_history = []

    for iteration in range(n_iterations):
        # Make predictions
        predictions = X @ weights

        # Calculate error
        errors = predictions - y

        # Calculate cost (MSE)
        cost = (1 / (2 * n_samples)) * np.sum(errors ** 2)
        cost_history.append(cost)

        # Calculate gradient
        gradient = (1 / n_samples) * (X.T @ errors)

        # Update weights
        weights = weights - learning_rate * gradient

    return weights, cost_history


# Train WITHOUT normalization
print("=" * 60)
print("GRADIENT DESCENT WITHOUT NORMALIZATION")
print("=" * 60)

learning_rate_unnorm = 0.0001  # Need very small LR!
n_iterations = 1000

weights_unnorm, cost_unnorm = gradient_descent(
    X, y, learning_rate_unnorm, n_iterations
)

print(f"\nLearning rate: {learning_rate_unnorm}")
print(f"Final weights: {weights_unnorm}")
print(f"Initial cost: {cost_unnorm[0]:.2f}")
print(f"Final cost: {cost_unnorm[-1]:.2f}")


# Normalize features (except bias term)
X_normalized = X.copy()
X_normalized[:, 1:] = (X[:, 1:] - X[:, 1:].mean(axis=0)) / X[:, 1:].std(axis=0)

print("\n" + "=" * 60)
print("GRADIENT DESCENT WITH NORMALIZATION")
print("=" * 60)

learning_rate_norm = 0.1  # Can use much larger LR!
weights_norm, cost_norm = gradient_descent(
    X_normalized, y, learning_rate_norm, n_iterations
)

print(f"\nLearning rate: {learning_rate_norm}")
print(f"Final weights: {weights_norm}")
print(f"Initial cost: {cost_norm[0]:.2f}")
print(f"Final cost: {cost_norm[-1]:.2f}")


# Visualization
fig, axes = plt.subplots(1, 2, figsize=(14, 5))

# Plot 1: Cost convergence
axes[0].plot(cost_unnorm, 'r-', linewidth=2, label='Without normalization')
axes[0].plot(cost_norm, 'g-', linewidth=2, label='With normalization')
axes[0].set_xlabel('Iteration', fontsize=12)
axes[0].set_ylabel('Cost (MSE)', fontsize=12)
axes[0].set_title('Cost Function Convergence', fontsize=14, fontweight='bold')
axes[0].legend()
axes[0].grid(True, alpha=0.3)

# Plot 2: Cost convergence (log scale)
axes[1].semilogy(cost_unnorm, 'r-', linewidth=2, label='Without normalization')
axes[1].semilogy(cost_norm, 'g-', linewidth=2, label='With normalization')
axes[1].set_xlabel('Iteration', fontsize=12)
axes[1].set_ylabel('Cost (MSE) - Log Scale', fontsize=12)
axes[1].set_title('Cost Convergence (Log Scale)', fontsize=14, fontweight='bold')
axes[1].legend()
axes[1].grid(True, alpha=0.3)

plt.tight_layout()
plt.show()

print("\n" + "=" * 60)
print("KEY OBSERVATIONS")
print("=" * 60)
print(f"Without normalization - needed LR={learning_rate_unnorm}")
print(f"With normalization - could use LR={learning_rate_norm} (1000x larger!)")
print(f"\nCost reduction without normalization: {cost_unnorm[0]:.2f} → {cost_unnorm[-1]:.2f}")
print(f"Cost reduction with normalization: {cost_norm[0]:.2f} → {cost_norm[-1]:.2f}")
print("\nConclusion: Normalization allows faster convergence and larger learning rates!")
```

<figure style="max-width: 900px; margin: auto; text-align: center;">
<img src="./assets/img32.webp"
    alt="Two plots of cost convergence over 1000 iterations: with normalization the cost drops almost instantly, without it slowly"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Gradient descent with and without normalization.</figcaption>
</figure>


<!-- ###################################################################### -->
### What This Code Shows
{: .no_toc }

The code demonstrates three critical points:

1. **Without normalization**, we need a tiny learning rate (0.0001) because the gradients are on wildly different scales. Use a larger learning rate and the algorithm explodes.

2. **With normalization**, we can use a learning rate 1000x larger (0.1) because all gradients are on the same scale.

3. **Convergence is much faster** with normalization. The cost drops smoothly and quickly, while without normalization it struggles to find the right direction.

Notice how in the log-scale plot, the green line (normalized) drops like a stone, while the red line (unnormalized) barely moves.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Few Words About the Vector Notation

The elegant way. Now that we understand the concept, let's write it in clean vector notation. This is how you'll see gradient descent written in textbooks and papers.

**Weight vector**:
* A vector is in lower case and bold.
* A vector is a column

$$\mathbf{w} = \begin{bmatrix} w_0 \\ w_1 \\ w_2 \\ \vdots \\ w_N \end{bmatrix}$$



**Feature vector** (for one sample):

$$\mathbf{x} = \begin{bmatrix} 1 \\ x_1 \\ x_2 \\ \vdots \\ x_N \end{bmatrix}$$



**Prediction**:
* Below, $$\mathbf{w}^T$$ means that the vector is transposed
* In a transposition, the first column becomes the first line, the second col the second line...
* Here the column vector becomes a line vector

$$\hat{y} = \mathbf{w}^T \mathbf{x} = \sum_{i=0}^{N} w_i \cdot x_i$$





**Cost function** (for all M observations):

$$C(\mathbf{w}) = \frac{1}{2M} \sum_{i=1}^{M} (\mathbf{w}^T \mathbf{x}^{(i)} - y^{(i)})^2$$




**Gradient**:

$$\nabla C(\mathbf{w}) = \frac{1}{M} \mathbf{X}^T (\mathbf{X}\mathbf{w} - \mathbf{y})$$

Where $$\mathbf{X}$$ is the matrix of all M samples (M rows, N+1 columns).

**Update rule**:

$$\mathbf{w} := \mathbf{w} - \alpha \cdot \nabla C(\mathbf{w})$$

That's it. One line. Beautiful.

This vectorized form is not only elegant—it's also **much faster** to compute because modern libraries (NumPy, PyTorch, TensorFlow) are optimized for matrix operations.


<!-- ###################################################################### -->
### Numerical Application
{: .no_toc }

Let's make one update by hand. Just to make sure we understand how the previous formulas are translated with values. Let's take a case where we have:
* 3 observations. $$M = 3$$.
* 4 features (including bias = 1). $$N + 1 = 4$$


***Excuse me... Including bias blah blah blah? Never heard about this guy... Can you tell me more?***
Do you remember, September... Do you remember Episode 1 when we translated mathematically the setup. In order to simplify we said that the source of the laser was at your chest and so the equation of the line was not $$y = a \cdot x + b$$ but simply $$y = a \cdot x$$ with a bias equal to 0. Here this is similar, we just make sure bias values are taken into account.



**The feature matrix $$\mathbf{X}$$:**

* There are 3 lines because we have 3 observations
* There are 4 columns because each observation has 4 features (study_hours, sleep_hours, ...)
* The first column is a bias, set to 1 here.
* The other columns correspond to feature_1, feature_2, feature_3.

$$
\mathbf{X} =
\begin{bmatrix}
1 & 2 & 1 & 0 \\
1 & 0 & 3 & 1 \\
1 & -1 & 2 & 2
\end{bmatrix}
$$

<!-- * Observation 1 : $$ x^{(1)} = [1, 2, 1, 0]^T$$
* Observation 2 : $$ x^{(2)} = [1, 0, 3, 1]^T$$
* Observation 3 : $$ x^{(3)} = [1, -1, 2, 2]^T$$ -->



**The vector of weights:**

The vector has 4 dimensions because we have 1 weight per feature and 4 features. The more important the feature, the greater its weight.

$$
\mathbf{w} =
\begin{bmatrix}
0.5 \\
-1.0 \\
2.0 \\
0.5
\end{bmatrix}
$$




**The target vector $$\mathbf{y}$$:**

The vector has 3 dimensions because there are 3 observations.

$$
\mathbf{y} =
\begin{bmatrix}
4 \\
1 \\
3
\end{bmatrix}
$$


**Predictions for each observation:**

We use the formula:

$$ \hat{y} = \mathbf{X}\mathbf{w}$$

It comes:

$$\begin{aligned}
\hat{y} & = \mathbf{X}\mathbf{w} \\
\hat{y} &  = \begin{bmatrix} 1 & 2 & 1 & 0 \\ 1 & 0 & 3 & 1 \\ 1 & -1 & 2 & 2 \end{bmatrix} \cdot \begin{bmatrix} 0.5 \\ -1.0 \\ 2.0 \\ 0.5 \end{bmatrix} \\
\hat{\mathbf{y}} & = \begin{bmatrix} 0.5 \\ 7 \\ 6.5 \end{bmatrix}
\end{aligned}$$


Let's compute the matrix/vector product by hand. Below, note how we take a line in the matrix $$\mathbf{X}$$ and multiply each of its components with the respective component in the vector $$\mathbf{w}$$ and sum them up. It comes:

*Observation 1*

$$
\hat{y}^{(1)} = 1 \cdot 0.5 + 2 \cdot (-1.0) + 1 \cdot 2.0 + 0 \cdot 0.5 = 0.5 - 2 + 2 = 0.5
$$

*Observation 2*

$$
\hat{y}^{(2)} = 1 \cdot 0.5 + 0 \cdot (-1.0) + 3 \cdot 2.0 + 1 \cdot 0.5
= 0.5 + 0 + 6 + 0.5 = 7
$$

*Observation 3*

$$
\hat{y}^{(3)} = 1 \cdot 0.5 + (-1) \cdot (-1.0) + 2 \cdot 2.0 + 2 \cdot 0.5
= 0.5 + 1 + 4 + 1 = 6.5
$$




**Compute the error vector:**

We use the formula:

$$ \mathbf{e} = \hat{\mathbf{y}} - \mathbf{y}$$

It comes:

$$\begin{aligned}
\mathbf{e} & = \hat{\mathbf{y}} - \mathbf{y} \\
\mathbf{e} & = \begin{bmatrix}0.5\\ 7\\ 6.5 \end{bmatrix} - \begin{bmatrix}4 \\1 \\3 \\\end{bmatrix} \\
\mathbf{e} & = \begin{bmatrix} -3.5\\ 6\\ 3.5 \end{bmatrix}
\end{aligned}$$












**Compute the gradient:**

We use the formula:

$$\begin{aligned}
\nabla C(\mathbf{w}) = \frac{1}{M} \mathbf{X}^T (\mathbf{X}\mathbf{w} - \mathbf{y}) \\
\nabla C(\mathbf{w}) = \frac{1}{M} \mathbf{X}^T (\hat{\mathbf{y}} - \mathbf{y}) \\
\nabla C(\mathbf{w}) = \frac{1}{M} \mathbf{X}^T (\mathbf{e}) \\
\end{aligned}$$



Let's first compute $$\mathbf{X}^T \mathbf{e}$$:

* Pay attention. $$\mathbf{X}^T$$ is the transposed matrix (lines become columns and columns become lines)

$$\begin{aligned}
\mathbf{X}^T \mathbf{e} & = \begin{bmatrix}1 & 1 & 1 \\ 2 & 0 & -1 \\ 1 & 3 & 2 \\ 0 & 1 & 2 \end{bmatrix} \cdot \begin{bmatrix} -3.5\\ 6\\ 3.5 \end{bmatrix} \\
\mathbf{X}^T \mathbf{e} & = \begin{bmatrix} 6 \\ -10.5 \\ 21.5 \\ 13 \end{bmatrix}
\end{aligned}$$




<!-- Multiplication "by hand":

*First component*

$$
1(-3.5) + 1(6) + 1(3.5) = 6
$$

*Second component*

$$
2(-3.5) + 0(6) + (-1)(3.5) = -10.5
$$

*Third component*

$$
1(-3.5) + 3(6) + 2(3.5) = 21.5
$$

*Fourth component*

$$
0(-3.5) + 1(6) + 2(3.5) = 13
$$ -->


Now, let's divide by $$M=3$$ and we get:

$$
\nabla C(\mathbf{w}) =
\begin{bmatrix}
2 \\
-3.5 \\
7.167 \\
4.333
\end{bmatrix}
$$


**Let's apply the update Rule**

We use the formula:

$$
\mathbf{w} := \mathbf{w} - \alpha \cdot \nabla C(\mathbf{w})
$$

If we choose a learning rate $$\alpha=0.1$$ we can write:



$$\begin{aligned}
\mathbf{w}_{\text{new}} & = \begin{bmatrix} 0.5 \\ -1.0 \\ 2.0 \\ 0.5 \end{bmatrix} - 0.1 \cdot \begin{bmatrix} 2 \\ -3.5 \\ 7.167 \\ 4.333 \end{bmatrix} \\
\mathbf{w}_{\text{new}} & = \begin{bmatrix} 0.5 - 0.2 \\ -1.0 + 0.35 \\ 2.0 - 0.7167 \\ 0.5 - 0.4333 \end{bmatrix} \\
\mathbf{w}_{\text{new}} & = \begin{bmatrix}0.3 \\ -0.65 \\ 1.2833 \\ 0.0667 \end{bmatrix}
\end{aligned}$$




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## A Word About High Dimensions

***Does this really work in 1_000 dimensions? Or 10_000?***

Yes, with a caveat however... The principle is exactly the same. But a few things change:

1. **It gets slower**: More dimensions mean more computations per iteration. But the algorithm still converges.

2. **You need more data**: The "[curse of dimensionality](https://en.wikipedia.org/wiki/Curse_of_dimensionality){:target="_blank"}" means that high-dimensional spaces are sparse. You need more training examples to learn reliable patterns.

3. **Local minima become common**: In high dimensions, especially with non-linear models (neural networks), there are many valleys. Gradient descent might get stuck in a **local minimum** instead of finding the global one. But modern techniques (momentum, adaptive learning rates) help a lot.

4. **You might use variants**: For very large datasets, "batch" gradient descent (what we've been doing) is slow. Stochastic Gradient Descent (SGD) uses one example at a time, and mini-batch SGD uses small batches. These are faster and often work better.

But the core idea—compute the gradient, take a step downhill—remains unchanged.

**Side Note:** More dimensions (more features) does not mean a better model. Here like in many other places "Perfect is the enemy of good". Next rainy Saturday morning look for **PCA**. Basically the idea is that most of the time Pareto is right and 20% of the dimensions explains 80% of the model and it is most of the time better to work with smaller number of dimensions. Then, if it is still raining Sunday morning look for **features engineering**. Here the idea is that, quite often, it is smart to compose a new dimension with 3 dimensions and to get rid of the latter.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Summary

* **Gradient descent generalizes beautifully**: The same principle from 1D and 2D extends to N dimensions. Compute partial derivatives for each parameter, update each one independently.

* **The gradient is a vector**: In N dimensions, $$\nabla C$$ has N components, each telling us how to adjust one parameter. It points uphill; we go the opposite direction.

* **Feature scaling is critical**: When features are on different scales, one dimension dominates the gradients. This causes slow convergence and requires tiny learning rates.

* **Normalization fixes the scale problem**: Standardization (z-score) or min-max scaling puts all features on equal footing. This allows faster convergence and larger learning rates.

* **Vectorized notation is elegant and fast**: Writing gradient descent in matrix form ($$\mathbf{w} := \mathbf{w} - \alpha \cdot \nabla C(\mathbf{w})$$) is not only cleaner but also much faster to compute.

* **The zigzag problem**: Without normalization, gradient descent zigzags through long, narrow valleys. With normalization, it takes the direct path.

* **It works in high dimensions**: The same algorithm works for 10 features or 10,000 features. The principle doesn't change, though practical considerations (speed, local minima, data requirements) become more important.




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Q&A - Checking for Understanding

* Why is feature normalization so important in N-dimensional gradient descent? What happens if you forget to normalize your features?

* If you have three features with ranges [0-5], [0-10], and [0-1000], which feature will dominate the gradients? Why?

* In the student exam score example, we used standardization. What would happen if we used min-max scaling instead? Would the algorithm still work?

* Explain in your own words what the gradient vector $$\nabla C$$ represents in N-dimensional space. Why do we move in the direction of $$-\nabla C$$?

* If you have 50 features and use a learning rate $$\alpha = 0.1$$ with normalized data, why can you use such a large learning rate compared to unnormalized data?

* Look at the vectorized update rule: $$\mathbf{w} := \mathbf{w} - \alpha \cdot \nabla C(\mathbf{w})$$. This single line updates all N weights simultaneously. How does this compare to writing N separate update equations?

* In the code example, why do we add a column of ones to the feature matrix $$X$$? What does the corresponding weight $$w_0$$ represent?

* The cost function for M samples is $$C(\mathbf{w}) = \frac{1}{2M} \sum_{i=1}^{M} (\mathbf{w}^T \mathbf{x}^{(i)} - y^{(i)})^2$$. Why do we divide by M? Why do we divide by 2?




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## What Is Next?

* [Part 1]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent.md%}){:target="_blank"}: where we discuss the gradient descent in 1D
* [Part 2]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_2d.md%}){:target="_blank"}: where we discuss the gradient descent in 2D
* [Part 3]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd.md%}){:target="_blank"}: where we generalize the gradient descent to N dimensions


Now that you understand the fundamentals of gradient descent, you're ready to explore more advanced topics:
- Stochastic Gradient Descent (SGD) and mini-batch variants
- Adaptive learning rates (Adam, RMSprop, Adagrad)
- Momentum and Nesterov acceleration
- Regularization techniques (L1, L2)
- Gradient descent in neural networks (backpropagation)

I recommend [this book](https://www.amazon.fr/dp/2100847686){:target="_blank"} (39€, Nov 2025) for your next steps.

<figure style="max-width: 225px; margin: auto; text-align: center;">
<img src="./assets/img38.webp"
    alt="Cover of Machine Learning avec Scikit-Learn, 3e édition, by Aurélien Géron, O'Reilly and Dunod, with a salamander"
    style="max-width: 100%; height: auto;"
    loading="lazy"
/>
<figcaption>Hands-On Machine Learning with Scikit-Learn, Keras, and TensorFlow, the next step after this series.</figcaption>
</figure>

It covers all the topics above (and much more) with clear explanations and practical code examples. You now have the foundations to understand everything in that book. Pay attention to the Edition number. Personally I prefer the English version because you read the words used by the ML community. There are other books but then the cost is clearly a problem (72€, 60€... They are crazy...).




<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
## Webliography

* [JupyterLab](https://jupyter.org/try-jupyter/lab/){:target="_blank"}. Where you can paste the scripts above.
* [Machine Learning avec Scikit-Learn](https://www.amazon.fr/dp/2100847686){:target="_blank"}
* [Flatland: A Romance of Many Dimensions by Edwin A. Abbott](https://www.amazon.fr/Flatland-Romance-Dimensions-Edwin-Abbott/dp/B0875SRH84){:target="_blank"}
* You’re welcome to share [comments or suggestions](https://github.com/40tude/40tude.github.io/discussions){:target="_blank"} on GitHub to help improve this article.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 00: Gradient and scale problem]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd.md%}) | [Back to episode 00: Gradient and scale problem ↺]({%link docs/09_ml_ai/002_gradient_descent/gradient_descent_nd.md%}) |
